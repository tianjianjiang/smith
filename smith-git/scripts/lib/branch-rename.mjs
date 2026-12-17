import { execFileSync } from "node:child_process";
import { commandSegments, gitInvocation, repositoryOptions, unwrappedCommandSegments } from "./git-command-tokenizer.mjs";

const SUBPROCESS_TIMEOUT_MS = 5000;
const SUBPROCESS_OPTIONS = {
  stdio: ["ignore", "pipe", "ignore"],
  encoding: "utf-8",
  timeout: SUBPROCESS_TIMEOUT_MS,
  killSignal: "SIGKILL",
};
const MOVE_FLAG = /^--move$|^-[a-zA-Z]*[mM]/;

// Git resolves the repository options itself, so several -C apply in order
// and a path it cannot read fails the call.
function git(cwd, options, args) {
  return execFileSync("git", ["-C", cwd, ...options, ...args], SUBPROCESS_OPTIONS).trim();
}

// The command as typed and behind wrappers: the unwrapped reading drops what
// follows a shell script and anything past its depth limit, so a rename that
// either reading finds is judged.
function branchInvocations(command) {
  const invocations = [];
  const seen = new Set();
  for (const tokens of [...commandSegments(command), ...unwrappedCommandSegments(command)]) {
    const parsed = gitInvocation(tokens);
    if (parsed === null || parsed.subcommand !== "branch") continue;
    const invocation = { args: parsed.args, options: repositoryOptions(parsed.globals) };
    const key = JSON.stringify(invocation);
    if (seen.has(key)) continue;
    seen.add(key);
    invocations.push(invocation);
  }
  return invocations;
}

// The GitHub repository is the one git selects with -C and --git-dir; --work-tree
// only changes which files a command acts on. With --git-dir git takes the
// current folder as the work tree, so the git folder is what names the repository.
function withoutWorkTree(options) {
  const kept = [];
  for (let index = 0; index < options.length; index += 1) {
    if (options[index] === "--work-tree") index += 1;
    else if (!options[index].startsWith("--work-tree=")) kept.push(options[index]);
  }
  return kept;
}

function pullRequestFolder(cwd, options) {
  const repositoryOnly = withoutWorkTree(options);
  const namesGitDir = repositoryOnly.some((option) => option === "--git-dir" || option.startsWith("--git-dir="));
  return git(cwd, repositoryOnly, ["rev-parse", namesGitDir ? "--absolute-git-dir" : "--show-toplevel"]);
}

function isRename(argumentTokens) {
  return argumentTokens.some((token) => MOVE_FLAG.test(token));
}

function branchBeingRenamed(argumentTokens, cwd, options) {
  const positionals = argumentTokens.filter((token) => !token.startsWith("-"));
  if (positionals.length >= 2) return positionals[0];
  if (positionals.length === 1) {
    try {
      return git(cwd, options, ["rev-parse", "--abbrev-ref", "HEAD"]);
    } catch {
      return "";
    }
  }
  return "";
}

const OPEN_PR_STATE_UNVERIFIABLE = Symbol("open-pr-state-unverifiable");

// gh runs in the top level of the repository git resolves from the options;
// without options that is the session's folder, as before.
function openPrState(branch, cwd, options) {
  try {
    const prCwd = options.length > 0 ? pullRequestFolder(cwd, options) : cwd;
    if (!prCwd) return OPEN_PR_STATE_UNVERIFIABLE;
    const output = execFileSync(
      "gh",
      ["pr", "list", "--head", branch, "--state", "open", "--json", "number"],
      { cwd: prCwd, ...SUBPROCESS_OPTIONS },
    ).trim();
    const prs = JSON.parse(output || "[]");
    return Array.isArray(prs) ? prs.map((pr) => pr.number) : [];
  } catch (error) {
    if (error && error.code === "ENOENT") return [];
    return OPEN_PR_STATE_UNVERIFIABLE;
  }
}

function blockedReason(branch, prNumbers) {
  const prs = prNumbers.map((n) => `#${n}`).join(", ");
  return [
    `Blocked: renaming branch '${branch}' would CLOSE its open PR (${prs})`,
    "on GitHub once the rename is pushed, and that close is UNRECOVERABLE -",
    "the PR cannot be reopened. Do NOT rename a branch that has an open PR.",
    "If the name is wrong, open a fresh correctly-named branch/PR and close",
    "this one deliberately, or keep the name. Per the",
    "branch_rename_closes_open_pr rule.",
  ].join(" ");
}

function unverifiableReason(branch) {
  return (
    `Could not verify open-PR state for branch '${branch}' (gh failed or timed ` +
    `out). Renaming a branch that has an open PR CLOSES it UNRECOVERABLY once ` +
    `pushed. Approve only if you are certain no open PR has '${branch}' as its ` +
    `head. Per the branch_rename_closes_open_pr rule.`
  );
}

// Judges a shell command that renames a branch. Returns null, or
// { decision: "deny", reason, summary } for a branch with an open pull
// request, or { decision: "ask", reason } when the state cannot be verified.
export function judgeBranchRename(command, cwd) {
  if (typeof command !== "string") return null;
  for (const { args: argumentTokens, options } of branchInvocations(command)) {
    if (!isRename(argumentTokens)) continue;
    const branch = branchBeingRenamed(argumentTokens, cwd, options);
    if (branch === "HEAD") continue;
    if (!branch) return { decision: "ask", reason: unverifiableReason("the current branch") };
    const state = openPrState(branch, cwd, options);
    if (state === OPEN_PR_STATE_UNVERIFIABLE) return { decision: "ask", reason: unverifiableReason(branch) };
    if (state.length > 0) {
      return { decision: "deny", summary: `rename of '${branch}', which has an open PR`, reason: blockedReason(branch, state) };
    }
  }
  return null;
}
