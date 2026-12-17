import { execFileSync } from "node:child_process";
import { existsSync, mkdirSync, readFileSync, readdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const SKILLS_ROOT = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "..");
const PROFILE_FOLDER = /^smith-review-.+/;
const PROFILE_FILE = "review-tools.json";
const RECEIPT_DIRECTORY = "smith-review-receipts";
const RECEIPT_ENTRY = /^(\S+)\s+(ran(?::\S*)?|NA:\S.*)$/;
const RECEIPT_SEPARATOR = "·";
const FALLBACK_BASE = "origin/main";
const LARGE_OUTPUT = 256 * 1024 * 1024;

function git(dir, args, input) {
  return execFileSync("git", ["-C", dir, ...args], {
    input,
    stdio: ["pipe", "pipe", "ignore"],
    encoding: "utf-8",
    maxBuffer: LARGE_OUTPUT,
  }).trim();
}

function gitOrNull(dir, args) {
  try {
    return git(dir, args);
  } catch {
    return null;
  }
}

function twoDigits(value) {
  return String(Math.trunc(Math.abs(value))).padStart(2, "0");
}

function localTimestamp(date = new Date()) {
  const offsetMinutes = -date.getTimezoneOffset();
  const sign = offsetMinutes >= 0 ? "+" : "-";
  const day = `${date.getFullYear()}-${twoDigits(date.getMonth() + 1)}-${twoDigits(date.getDate())}`;
  const time = `${twoDigits(date.getHours())}:${twoDigits(date.getMinutes())}:${twoDigits(date.getSeconds())}`;
  return `${day}T${time}${sign}${twoDigits(offsetMinutes / 60)}:${twoDigits(offsetMinutes % 60)}`;
}

function loadProfiles() {
  return readdirSync(SKILLS_ROOT)
    .filter((name) => PROFILE_FOLDER.test(name) && existsSync(join(SKILLS_ROOT, name, PROFILE_FILE)))
    .sort()
    .map((name) => readProfile(join(SKILLS_ROOT, name, PROFILE_FILE)));
}

function readProfile(path) {
  try {
    return JSON.parse(readFileSync(path, "utf-8"));
  } catch (error) {
    throw new Error(`${path} is unreadable: ${String(error.message).split("\n")[0]}`);
  }
}

function applicableProfiles(profiles, tools) {
  return profiles.filter(
    (profile) => (profile.activeWhenEnv && process.env[profile.activeWhenEnv]) || profile.tools.some((tool) => tools.has(tool)),
  );
}

function agentListProblems(tool, status, profiles) {
  if (status.startsWith("NA:")) return [];
  const profile = profiles.find((candidate) => candidate.agentTool === tool);
  if (!profile) return status === "ran" ? [] : [`${tool} takes plain "ran", not an agent list`];
  const agents = status.startsWith("ran:") ? status.slice(4).split(",") : [];
  if (agents.every((agent) => agent === "")) return [`${tool} must name the agents that ran: ${tool} ran:«agent,…»`];
  const problems = [];
  if (agents.includes("")) problems.push(`${tool} has an empty agent name; separate agents with single commas`);
  const named = agents.filter(Boolean);
  if (new Set(named).size !== named.length) problems.push(`${tool} names an agent twice`);
  const unknown = named.filter((agent) => !profile.agents.includes(agent));
  problems.push(...unknown.map((agent) => `${tool} names unknown agent "${agent}"; known: ${profile.agents.join(", ")}`));
  if (!agents.includes(profile.alwaysRunAgent)) problems.push(`${tool} must include ${profile.alwaysRunAgent}`);
  return problems;
}

function receiptProblems(line) {
  const profiles = loadProfiles();
  const entries = [];
  const problems = [];
  for (const entry of String(line).split(RECEIPT_SEPARATOR).map((part) => part.trim()).filter(Boolean)) {
    const match = RECEIPT_ENTRY.exec(entry);
    if (match) entries.push([match[1], match[2]]);
    else problems.push(`unreadable entry "${entry}"; write «tool» ran or «tool» NA:«reason»${agentForms(profiles)}`);
  }
  if (entries.length === 0 && problems.length === 0) problems.push("receipt has no entries");
  const statusByTool = new Map(entries);
  const applicable = applicableProfiles(profiles, new Set(statusByTool.keys()));
  for (const [tool, status] of entries) problems.push(...agentListProblems(tool, status, applicable));
  for (const profile of applicable) {
    for (const tool of profile.tools) {
      const ranForm = tool === profile.agentTool ? "ran:«agent,…»" : "ran";
      if (!statusByTool.has(tool)) problems.push(`${tool} has no "${ranForm}" or "NA:«reason»"`);
    }
  }
  return problems;
}

function agentForms(profiles) {
  return profiles
    .filter((profile) => profile.agentTool)
    .map((profile) => `, or ${profile.agentTool} ran:«agent,…» without spaces`)
    .join("");
}

function defaultBase(root) {
  return gitOrNull(root, ["symbolic-ref", "--short", "refs/remotes/origin/HEAD"]) || FALLBACK_BASE;
}

export function reviewedChange(dir, requestedBase) {
  const root = gitOrNull(dir, ["rev-parse", "--show-toplevel"]);
  if (!root) return { problem: "not inside a git work tree" };
  const base = requestedBase || defaultBase(root);
  const mergeBase = gitOrNull(root, ["merge-base", base, "HEAD"]);
  if (!mergeBase) return { problem: `no merge base between ${base} and HEAD` };
  const diff = git(root, ["diff", "--binary", "--no-textconv", "--no-ext-diff", "--no-color", mergeBase, "HEAD"]);
  if (diff === "") return { problem: `HEAD has no change against ${base}` };
  const changeId = git(root, ["patch-id", "--verbatim"], `${diff}\n`).split(" ")[0];
  const receipts = join(git(root, ["rev-parse", "--path-format=absolute", "--git-common-dir"]), RECEIPT_DIRECTORY);
  const dirty = git(root, ["status", "--porcelain", "--untracked-files=all"]) !== "";
  return { root, base, changeId, path: join(receipts, changeId), receipts, dirty };
}

export function receiptState(change) {
  let receipt;
  try {
    receipt = JSON.parse(readFileSync(change.path, "utf-8"));
  } catch {
    return "missing";
  }
  if (!receipt) return "missing";
  if (receipt.changeId !== change.changeId) return "mismatched";
  return receiptProblems(receipt.receipt).length === 0 ? "present" : "incomplete";
}

export function writeReviewReceipt(dir, line, requestedBase) {
  const problems = receiptProblems(line);
  if (problems.length > 0) throw new Error(`receipt refused: ${problems.join("; ")}`);
  const change = reviewedChange(dir, requestedBase);
  if (change.problem) throw new Error(`receipt refused: ${change.problem}`);
  if (change.dirty) {
    throw new Error("receipt refused: the working tree has uncommitted changes; commit them so the receipt names what was reviewed");
  }
  mkdirSync(change.receipts, { recursive: true });
  const head = git(change.root, ["rev-parse", "HEAD"]);
  writeFileSync(
    change.path,
    JSON.stringify({ changeId: change.changeId, base: change.base, head, receipt: String(line).trim(), writtenAt: localTimestamp() }) + "\n",
  );
  return change;
}

export function checkProfiles() {
  loadProfiles();
}
