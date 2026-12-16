# Intent: a harness-neutral core for stack-merge-guard

## Problem

The decision whether `gh pr merge --delete-branch` would delete the base branch of an open pull request lives inside a Claude Code hook script, next to the
code that reads the hook's JSON input and writes its output. Pi has no such
hook, so the same rule cannot be enforced there from the same code.

## Proposed outcome

- `smith-gh-pr/scripts/lib/stack-merge.mjs` makes that decision and says what to do instead; it knows no
  harness.
- The Claude Code hook `smith-ctx-claude/scripts/stack-merge-guard.mjs` becomes an adapter over it, with the same
  decisions and reasons as before.
- A pi extension, `smith-ctx-pi/scripts/stack-merge-guard.mjs`
  (`docs/smith-ctx-pi/scripts/stack-merge-guard.mjs/`), is a second adapter.

## Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-gh-pr/scripts/lib/stack-merge.mjs` (new), `smith-ctx-claude/scripts/stack-merge-guard.mjs` (adapter), `tests/smith-ctx-claude/scripts/stack-merge-guard.sh`
  (unchanged), `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The rule is the stacked pull request rules of `smith-gh-pr/SKILL.md`; the decision of this module does not change.
- The module names no Claude Code file, folder or variable and no pi API.

## Open questions

None.

## Out of scope

- A change of what the rule forbids.
