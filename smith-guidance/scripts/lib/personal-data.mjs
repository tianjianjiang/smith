import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import {
  MINIMUM_IDENTIFIER_LENGTH,
  carriesProtectedString,
  identifiersFromGitListing,
  usableIdentifiers,
} from "./protected-text.mjs";

const GIT_IDENTITY_KEYS = "^user\\.(email|name)$";
const GIT_NO_MATCH_STATUS = 1;
const GIT_READ_TIMEOUT_MILLISECONDS = 2000;

function refusal(sourceNote) {
  return [
    "Blocked: this tool call carries a string from the user's protected",
    "personal data. An agent or subagent must not use the user's personal",
    "data: not in a command, URL, header, payload, file, search query, or",
    "subagent prompt. Take a route that needs none. If a service requires",
    "some, skip that service and say so in your report. There is no",
    "override: an action that needs the user's personal data is the user's",
    `to run. ${sourceNote}`,
  ].join(" ");
}

function configuredIdentifiers(configPath) {
  if (!configPath) return { entries: [], usable: true };
  let listed;
  try {
    listed = JSON.parse(readFileSync(configPath, "utf-8")).protectedIdentifiers;
  } catch (error) {
    return { entries: [], usable: error.code === "ENOENT" };
  }
  if (!Array.isArray(listed)) return { entries: [], usable: false };
  const entries = listed.filter((entry) => typeof entry === "string");
  return { entries, usable: entries.length === listed.length };
}

function gitIdentifiers(directory) {
  try {
    const listing = execFileSync("git", ["config", "--get-regexp", GIT_IDENTITY_KEYS], {
      cwd: directory,
      stdio: ["ignore", "pipe", "ignore"],
      encoding: "utf-8",
      timeout: GIT_READ_TIMEOUT_MILLISECONDS,
    });
    return { entries: identifiersFromGitListing(listing), usable: true };
  } catch (error) {
    return { entries: [], usable: error.status === GIT_NO_MATCH_STATUS };
  }
}

function advisories(configPath, configured, fromGit, identifiers) {
  const notes = [];
  if (!configured.usable) {
    notes.push(
      `${configPath} could not be read as JSON holding a ` +
        "protectedIdentifiers array of strings, so NOT everything it lists " +
        "is protected. Only the user can repair it.",
    );
  }
  if (!fromGit.usable) {
    notes.push(
      "git could not be read, so git's user.email and user.name are NOT " +
        "protected on this call.",
    );
  }
  if (identifiers.skipped > 0) {
    notes.push(
      `${identifiers.skipped} protected entries were skipped because they ` +
        `are shorter than ${MINIMUM_IDENTIFIER_LENGTH} characters or are ` +
        "part of the home directory path, which nearly every tool call " +
        "carries; use longer, whole strings.",
    );
  }
  if (identifiers.usable.length === 0) {
    notes.push("no protected string is in force, so nothing is protected.");
  }
  return notes;
}

// Judges the input of one tool call. `directory` is where git reads the
// user's identity; `configPath` is a JSON file with a protectedIdentifiers
// array, or null for none; `sourceNote` ends the refusal and says where the
// rule is documented. Returns null, { decision: "deny", reason, summary } when
// the call carries a protected string, or { decision: "advise", message } when
// the call may pass but some protection is not in force.
export function judgePersonalData({ toolInput, directory, configPath, homeDirectory, sourceNote }) {
  const configured = configuredIdentifiers(configPath);
  const fromGit = gitIdentifiers(directory);
  const identifiers = usableIdentifiers([...fromGit.entries, ...configured.entries], homeDirectory);
  if (carriesProtectedString(toolInput, identifiers.usable)) {
    return { decision: "deny", reason: refusal(sourceNote), summary: "a string of the user's protected personal data" };
  }
  const notes = advisories(configPath, configured, fromGit, identifiers);
  return notes.length ? { decision: "advise", message: `personal-data-guard: ${notes.join(" ")}` } : null;
}
