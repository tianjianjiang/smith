import { existsSync } from "node:fs";
import { dirname, join } from "node:path";
import { git } from "./git-run.mjs";

const PROTECTED_BRANCHES = ["main", "master", "develop"];

// Write may create files in not-yet-existing directories; git -C needs one
// that exists, so walk up to the nearest existing ancestor.
function nearestExistingDir(file) {
  let dir = dirname(file);
  while (!existsSync(dir)) {
    const up = dirname(dir);
    if (up === dir) return "";
    dir = up;
  }
  return dir;
}

function protectedBranches(dir) {
  const protectedSet = new Set(PROTECTED_BRANCHES);
  try {
    const originHead = git(dir, ["symbolic-ref", "--quiet", "refs/remotes/origin/HEAD"]);
    const defaultBranch = originHead.split("/").pop();
    if (defaultBranch) protectedSet.add(defaultBranch);
  } catch {
    return protectedSet;
  }
  return protectedSet;
}

function ignoredByGit(dir, file) {
  try {
    git(dir, ["check-ignore", "-q", "--", file]);
    return true;
  } catch {
    return false;
  }
}

// Judges an edit of `file` (an absolute path, or "" when the tool gives none)
// in the repository around it; `directory` stands in when there is no file.
// `remedy` is the sentence that says how to branch, written by the harness;
// `optOutMarker` is a path under the repository root whose presence turns the
// check off, or null for none. Returns null, or { decision: "deny", reason,
// summary }. Any uncertainty returns null: a guard must not break unrelated
// edits.
export function judgeBranchEdit({ file, directory, remedy, optOutMarker = null }) {
  const dir = file ? nearestExistingDir(file) : directory;
  if (!dir) return null;

  let repoRoot;
  try {
    repoRoot = git(dir, ["rev-parse", "--show-toplevel"]);
  } catch {
    return null;
  }

  if (optOutMarker && existsSync(join(repoRoot, optOutMarker))) return null;
  if (file && ignoredByGit(dir, file)) return null;

  let branch;
  try {
    branch = git(dir, ["rev-parse", "--abbrev-ref", "HEAD"]);
  } catch {
    return null;
  }
  if (!protectedBranches(dir).has(branch)) return null;

  const optOut = optOutMarker ? ` Per-repo opt-out: touch ${optOutMarker} in the repo root.` : "";
  return {
    decision: "deny",
    summary: `edit on protected branch '${branch}'`,
    reason: `Blocked: edit on protected branch '${branch}' of ${repoRoot}. ${remedy}${optOut}`,
  };
}
