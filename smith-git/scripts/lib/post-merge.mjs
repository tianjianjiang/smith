import { UNWRAP_DEPTH_EXCEEDED, unwrappedCommandSegments } from "./git-command-tokenizer.mjs";

const DEFERRED_MERGE_FLAGS = new Set(["--auto", "--disable-auto"]);
const HELP_FLAGS = new Set(["--help", "-h"]);

function ghSubcommandIndex(tokens) {
  let index = 1;
  while (index < tokens.length) {
    const token = tokens[index];
    if (token === "-R" || token === "--repo") {
      index += 2;
      continue;
    }
    if (token.startsWith("-")) {
      index += 1;
      continue;
    }
    break;
  }
  return index;
}

function flagName(token) {
  if (token.startsWith("--") && token.includes("=")) return token.slice(0, token.indexOf("="));
  return token;
}

function isHelpInvocation(tokens) {
  return tokens.slice(1).some((token) => HELP_FLAGS.has(flagName(token)));
}

function defersMerge(args) {
  return args.some((token) => DEFERRED_MERGE_FLAGS.has(flagName(token)));
}

function mergesImmediately(command) {
  const segments = unwrappedCommandSegments(command);
  if (segments[UNWRAP_DEPTH_EXCEEDED]) return false;
  for (const tokens of segments) {
    if (tokens[0] !== "gh") continue;
    if (isHelpInvocation(tokens)) continue;
    const subcommandIndex = ghSubcommandIndex(tokens);
    if (tokens[subcommandIndex] !== "pr" || tokens[subcommandIndex + 1] !== "merge") continue;
    if (defersMerge(tokens.slice(subcommandIndex + 2))) continue;
    return true;
  }
  return false;
}

// The reminder. `harnessSentence` is what one harness adds about its own
// tools, placed before the note on gh versions; none for a harness that has
// nothing to add.
function reminder(harnessSentence) {
  return (
    "post-merge-pull-reminder: a `gh pr merge` just ran. If it merged, " +
    "fast-forward-only pull the repository's default branch in the primary " +
    "checkout so it reflects the merge — after any pull request merge this is " +
    "decide-and-do, not optional " +
    "(see @smith-gh-pr and @smith-worktree). From the primary checkout: " +
    "`git switch «default-branch» && git pull --ff-only`. " +
    (harnessSentence ? harnessSentence + " " : "") +
    "Note: run from a worktree, `--delete-branch` on gh older than 2.99.0 can " +
    "print `fatal: '«default-branch»' is already used by worktree …` even " +
    "though the merge succeeded, and a squash merge can leave an orphan local " +
    "branch to delete (@smith-worktree Sync-After-Squash-Merge)."
  );
}

// Judges a shell command. Returns null, or { message } when the command merges
// a pull request at once.
export function judgePostMerge(command, harnessSentence = "") {
  if (typeof command !== "string") return null;
  let merged;
  try {
    merged = mergesImmediately(command);
  } catch {
    return null;
  }
  return merged ? { message: reminder(harnessSentence) } : null;
}
