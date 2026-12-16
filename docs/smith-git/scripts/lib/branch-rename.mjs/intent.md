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
