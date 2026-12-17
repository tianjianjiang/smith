import { execFileSync } from "node:child_process";
import {
  UNWRAP_DEPTH_EXCEEDED,
  gitInvocation,
  repositoryOptions,
  unwrappedCommandSegments,
} from "./git-command-tokenizer.mjs";

const SUBPROCESS_TIMEOUT_MS = 5000;
const SUBPROCESS_OPTIONS = {
  stdio: ["ignore", "pipe", "ignore"],
  encoding: "utf-8",
  timeout: SUBPROCESS_TIMEOUT_MS,
  killSignal: "SIGKILL",
};

const UNVERIFIABLE = Symbol("unverifiable");
const DEPTH_EXCEEDED = Symbol("depth-exceeded");
const AMEND_FLAG = "--amend";
const NO_AMEND_FLAG = "--no-amend";
const AMEND_MIN_PREFIX_LENGTH = "--am".length;
const NO_AMEND_MIN_PREFIX_LENGTH = "--no-am".length;

const AMEND_VALUE_TAKING_FLAGS = new Set([
  "-m",
  "--message",
  "-F",
  "--file",
  "-C",
  "--reuse-message",
  "-c",
  "--reedit-message",
  "-A",
  "--author",
  "--date",
  "-t",
  "--template",
  "--fixup",
  "--squash",
]);

function isAmendFlag(token) {
  return token.length >= AMEND_MIN_PREFIX_LENGTH && AMEND_FLAG.startsWith(token);
}

function isNoAmendFlag(token) {
  return token.length >= NO_AMEND_MIN_PREFIX_LENGTH && NO_AMEND_FLAG.startsWith(token);
}

function lastAmendFlagIsPositive(args) {
  let result = false;
  for (let index = 0; index < args.length; index += 1) {
    const token = args[index];
    if (AMEND_VALUE_TAKING_FLAGS.has(token)) {
      index += 1;
      continue;
    }
    if (isAmendFlag(token)) {
      result = true;
      continue;
    }
    if (isNoAmendFlag(token)) {
      result = false;
    }
  }
  return result;
}

// The repository options of each amend in the command, in order, or
// DEPTH_EXCEEDED when the command could not be fully unwrapped.
function amendedRepositories(command) {
  const segments = unwrappedCommandSegments(command);
  if (segments[UNWRAP_DEPTH_EXCEEDED]) return DEPTH_EXCEEDED;
  const repositories = [];
  for (const tokens of segments) {
    const parsed = gitInvocation(tokens);
    if (parsed !== null && parsed.subcommand === "commit" && lastAmendFlagIsPositive(parsed.args)) {
      repositories.push(repositoryOptions(parsed.globals));
    }
  }
  return repositories;
}

// Git resolves the options itself, so several -C apply in order and a path it
// cannot read fails the call.
function git(cwd, options, args) {
  try {
    return execFileSync("git", ["-C", cwd, ...options, ...args], SUBPROCESS_OPTIONS).trim();
  } catch {
    return UNVERIFIABLE;
  }
}

function otherBranchesAtHead(cwd, options) {
  const currentBranch = git(cwd, options, ["rev-parse", "--abbrev-ref", "HEAD"]);
  if (currentBranch === UNVERIFIABLE) return UNVERIFIABLE;
  if (currentBranch === "HEAD") return [];

  const pointsAtHead = git(cwd, options, ["branch", "--points-at", "HEAD", "--format=%(refname:short)"]);
  if (pointsAtHead === UNVERIFIABLE) return UNVERIFIABLE;

  return pointsAtHead
    .split("\n")
    .filter(Boolean)
    .filter((branch) => branch !== currentBranch);
}

function sharedCommitReason(others) {
  const branches = others.map((branch) => `'${branch}'`).join(", ");
  const verb = others.length > 1 ? "also point" : "also points";
  return (
    `git commit --amend would rewrite HEAD, but ${branches} ${verb} at the same ` +
    "commit -- this branch has no commit of its own yet, so the commit being " +
    "amended most likely belongs to a parent/base branch, not this one. Per " +
    "reference_amend_on_fresh_stacked_branch_rewrites_parent: check `git log " +
    "--oneline -2` first. Approve only if you specifically intend to rewrite " +
    "that shared commit; otherwise use a new `git commit` instead of `--amend`."
  );
}

function depthExceededReason() {
  return (
    "A shell-wrapped command was nested too deeply to fully unwrap, so " +
    "whether it is a `git commit --amend` that would rewrite a commit shared " +
    "with another branch could not be checked. Approve only if you are " +
    "certain this command does not amend a commit shared with another branch."
  );
}

function unverifiableReason() {
  return (
    "Could not verify whether HEAD is also the tip of another local branch (git " +
    "failed or timed out) before this `git commit --amend`. Approve only if you " +
    "are certain the commit being amended belongs to the current branch alone."
  );
}

function internalErrorReason() {
  return (
    "An internal error occurred while checking whether this `git commit --amend` " +
    "would rewrite a commit shared with another branch, so the check could not " +
    "complete. Approve only if you are certain the commit being amended belongs " +
    "to the current branch alone."
  );
}

// Judges a shell command that may amend the commit at HEAD. Returns null, or
// { decision: "ask", reason } when the commit is shared with another local
// branch or the check could not finish.
export function judgeAmend(command, cwd) {
  if (typeof command !== "string") return null;
  try {
    const repositories = amendedRepositories(command);
    if (repositories === DEPTH_EXCEEDED) return { decision: "ask", reason: depthExceededReason() };
    for (const options of repositories) {
      const others = otherBranchesAtHead(cwd, options);
      if (others === UNVERIFIABLE) return { decision: "ask", reason: unverifiableReason() };
      if (others.length > 0) return { decision: "ask", reason: sharedCommitReason(others) };
    }
    return null;
  } catch {
    return { decision: "ask", reason: internalErrorReason() };
  }
}
