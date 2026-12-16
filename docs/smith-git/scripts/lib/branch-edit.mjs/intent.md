# Intent: a harness-neutral core for branch-guard

## Problem

The decision whether an edit of a file happens in a repository that sits on its default branch lives inside a Claude Code hook script, next to the
code that reads the hook's JSON input and writes its output. Pi has no such
hook, so the same rule cannot be enforced there from the same code.

## Proposed outcome

- `smith-git/scripts/lib/branch-edit.mjs` makes that decision and says what to do instead; it knows no
  harness.
- The Claude Code hook `smith-git/scripts/hooks/branch-guard.mjs` becomes an adapter over it, with the same
  decisions and reasons as before.
- A pi extension, `smith-ctx-pi/scripts/branch-guard.mjs`
  (`docs/smith-ctx-pi/scripts/branch-guard.mjs/`), is a second adapter.

## Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-git/scripts/lib/branch-edit.mjs` (new), `smith-git/scripts/hooks/branch-guard.mjs` (adapter), `tests/smith-git/scripts/hooks/branch-guard.sh`
  (unchanged), `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The rule is the branch-first rule of `smith-git/SKILL.md`; the decision of this module does not change.
- The module names no Claude Code file, folder or variable and no pi API.

## Open questions

None.

## Out of scope

- A change of what the rule forbids.
