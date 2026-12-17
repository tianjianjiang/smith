# Intent: a harness-neutral core for branch-rename-open-pr

## Problem

The decision whether a shell command renames a branch that has an open pull request lives inside a Claude Code hook script, next to the
code that reads the hook's JSON input and writes its output. Pi has no such
hook, so the same rule cannot be enforced there from the same code.

## Proposed outcome

- `smith-git/scripts/lib/branch-rename.mjs` makes that decision and says what to do instead; it knows no
  harness.
- The Claude Code hook `smith-ctx-claude/scripts/branch-rename-open-pr.mjs` becomes an adapter over it, with the same
  decisions and reasons as before.
- A pi extension, `smith-ctx-pi/scripts/branch-rename-open-pr.mjs`
  (`docs/smith-ctx-pi/scripts/branch-rename-open-pr.mjs/`), is a second adapter.

## Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-git/scripts/lib/branch-rename.mjs` (new), `smith-ctx-claude/scripts/branch-rename-open-pr.mjs` (adapter), `tests/smith-ctx-claude/scripts/branch-rename-open-pr.sh`
  (unchanged), `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The rule is the rule that renaming a branch closes its open pull request for good; the decision of this module does not change.
- The module names no Claude Code file, folder or variable and no pi API.

## Open questions

None.

## Out of scope

- A change of what the rule forbids.

## 2026-12-17: a rename behind a wrapper, and in the named repository

### Problem

A rename behind a wrapper, such as `env X=1 git branch -m a b` or
`timeout 5 git branch -m a b`, is not seen, so a branch with an open pull
request can be renamed, and that closes the pull request for good. A rename
in `git -C «other repository» branch -m …` is judged against the session's
folder: the current branch and the open pull request are looked up in the
wrong repository.

### Proposed outcome

- A rename behind `env`, `timeout`, `exec`, `nice`, `nohup`, `command` or a
  qualified path to `git` is judged like a bare one.
- The branch and its open pull requests are looked up in the repository that
  git resolves from the command's `-C`, `--git-dir` and `--work-tree` options.
- When git cannot resolve that repository, the guard asks, as it does today
  when the pull request state cannot be read.

### Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-git/scripts/lib/branch-rename.mjs`, the shared reader of the command in
  `smith-git/scripts/lib/git-command-tokenizer.mjs`, and both adapters.

### Constraints

- No text that the guard shows changes.
- Nothing the guard blocks or asks about today stops being blocked or asked about.

### Open questions

None.

### Out of scope

- A command nested so deeply that the reader gives up: the guard behaves as it did.
- A `cd «folder» &&` before the command, and a `GIT_DIR=«path»` assignment.
