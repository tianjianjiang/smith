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
const PUBLIC_ADDRESS_ENDING = "@users.noreply.github.com";
const ENDS_IN_LETTER_OR_DIGIT = /[\p{L}\p{N}]$/u;

function refusal(sourceNote) {
  return [
    "Blocked: this tool call carries a string from the user's protected",
    "personal data. An agent or subagent must not use the user's personal",
    "data: not in a command, URL, header, payload, file, search query, or",
    "subagent prompt. Take a route that needs none. If a service requires",
    "some, skip that service and say so in your report. There is no",
    "override: an action that needs the user's personal data is the user's",
    "to run. The user's public signature is not personal data:",
    "`«git user.name» <«git user.email»>`, when the address ends in",
    `${PUBLIC_ADDRESS_ENDING}, may stand in the text that a file-write tool`,
    `writes to a file, not directly after a letter or a digit. ${sourceNote}`,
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

function valueInForce(listing, key) {
  return listing.split("\n").findLast((line) => line.startsWith(`${key} `))?.slice(key.length + 1);
}

function publicSignature(listing) {
  const name = valueInForce(listing, "user.name");
  const address = valueInForce(listing, "user.email");
  return name && address?.endsWith(PUBLIC_ADDRESS_ENDING) ? `${name} <${address}>` : null;
}

function gitIdentifiers(directory) {
  try {
    const listing = execFileSync("git", ["config", "--get-regexp", GIT_IDENTITY_KEYS], {
      cwd: directory,
      stdio: ["ignore", "pipe", "ignore"],
      encoding: "utf-8",
      timeout: GIT_READ_TIMEOUT_MILLISECONDS,
    });
    return { entries: identifiersFromGitListing(listing), signature: publicSignature(listing), usable: true };
  } catch (error) {
    return { entries: [], usable: error.status === GIT_NO_MATCH_STATUS };
  }
}

function withoutSignature(toolInput, writtenTextKey, signature) {
  const leaveOut = (found, at, text) => (ENDS_IN_LETTER_OR_DIGIT.test(text.slice(0, at)) ? found : "\n");
  return JSON.parse(
    JSON.stringify(toolInput, (key, value) =>
      key === writtenTextKey && typeof value === "string" ? value.replaceAll(signature, leaveOut) : value,
    ),
  );
}

function carriesUnsignedString(toolInput, writtenTextKey, signature, identifiers) {
  const isPartOfSignature = (identifier) => carriesProtectedString(signature, [identifier]);
  return (
    carriesProtectedString(toolInput, identifiers.filter((identifier) => !isPartOfSignature(identifier))) ||
    carriesProtectedString(withoutSignature(toolInput, writtenTextKey, signature), identifiers.filter(isPartOfSignature))
  );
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
// rule is documented. `writtenTextKey` is the key that holds, at any depth, the
// text that a file-write tool writes to a file, and is absent for every other
// tool: the user's public signature is left out of the judgment there.
// Returns null, { decision: "deny", reason, summary } when
// the call carries a protected string, or { decision: "advise", message } when
// the call may pass but some protection is not in force.
export function judgePersonalData({ toolInput, writtenTextKey, directory, configPath, homeDirectory, sourceNote }) {
  const configured = configuredIdentifiers(configPath);
  const fromGit = gitIdentifiers(directory);
  const identifiers = usableIdentifiers([...fromGit.entries, ...configured.entries], homeDirectory);
  const isBlocked =
    fromGit.signature && writtenTextKey
      ? carriesUnsignedString(toolInput, writtenTextKey, fromGit.signature, identifiers.usable)
      : carriesProtectedString(toolInput, identifiers.usable);
  if (isBlocked) {
    return { decision: "deny", reason: refusal(sourceNote), summary: "a string of the user's protected personal data" };
  }
  const notes = advisories(configPath, configured, fromGit, identifiers);
  return notes.length ? { decision: "advise", message: `personal-data-guard: ${notes.join(" ")}` } : null;
}
