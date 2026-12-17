# Intent: a harness-neutral core for amend-shared-commit-guard

## Problem

The decision whether `git commit --amend` would rewrite a commit that another local branch also points at lives inside a Claude Code hook script, next to the
code that reads the hook's JSON input and writes its output. Pi has no such
hook, so the same rule cannot be enforced there from the same code.

## Proposed outcome

- `smith-git/scripts/lib/amend-shared.mjs` makes that decision and says what to do instead; it knows no
  harness.
- The Claude Code hook `smith-ctx-claude/scripts/amend-shared-commit-guard.mjs` becomes an adapter over it, with the same
  decisions and reasons as before.
- A pi extension, `smith-ctx-pi/scripts/amend-shared-commit-guard.mjs`
  (`docs/smith-ctx-pi/scripts/amend-shared-commit-guard.mjs/`), is a second adapter.

## Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-git/scripts/lib/amend-shared.mjs` (new), `smith-ctx-claude/scripts/amend-shared-commit-guard.mjs` (adapter), `tests/smith-ctx-claude/scripts/amend-shared-commit-guard.sh`
  (unchanged), `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The rule is the rule that an amend must not rewrite a parent branch's tip, in `smith-git/SKILL.md`; the decision of this module does not change.
- The module names no Claude Code file, folder or variable and no pi API.

## Open questions

None.

## Out of scope

- A change of what the rule forbids.

## 2026-12-17: the command names the repository

### Problem

The module judges the folder the session works in. A command such as
`git -C «other repository» commit --amend` amends the other repository, so the
answer is given for the wrong one: a shared commit goes unseen, and an unshared
one is questioned. An amend behind `timeout` or `exec` is not seen at all.

### Proposed outcome

- The repository judged is the one git itself resolves from the command's own
  `-C`, `--git-dir` and `--work-tree` options.
- A path that does not exist, or a folder git cannot read, gets the question
  that an unreadable state gets today.
- An amend behind `timeout` or `exec` is judged like any other.

### Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-git/scripts/lib/amend-shared.mjs`, the shared reader of the command in
  `smith-git/scripts/lib/git-command-tokenizer.mjs`
  (`docs/smith-git/scripts/lib/git-command-tokenizer.mjs/`), and both adapters.

### Constraints

- No text that the guard shows changes.
- Nothing the guard asks about today stops being asked about.

### Open questions

None.

### Out of scope

- A `cd «folder» &&` before the command, and a `GIT_DIR=«path»` assignment in
  front of it.
