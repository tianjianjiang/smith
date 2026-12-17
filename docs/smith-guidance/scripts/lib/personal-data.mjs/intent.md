# Intent: a harness-neutral core for personal-data-guard

## Problem

The decision whether the input of a tool call carries a string of the user's protected personal data lives inside a Claude Code hook script, next to the
code that reads the hook's JSON input and writes its output. Pi has no such
hook, so the same rule cannot be enforced there from the same code.

## Proposed outcome

- `smith-guidance/scripts/lib/personal-data.mjs` makes that decision and says what to do instead; it knows no
  harness.
- The Claude Code hook `smith-ctx-claude/scripts/personal-data-guard.mjs` becomes an adapter over it, with the same
  decisions and reasons as before.
- A pi extension, `smith-ctx-pi/scripts/personal-data-guard.mjs`
  (`docs/smith-ctx-pi/scripts/personal-data-guard.mjs/`), is a second adapter.

## Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-guidance/scripts/lib/personal-data.mjs` (new), `smith-ctx-claude/scripts/personal-data-guard.mjs` (adapter), `tests/smith-ctx-claude/scripts/personal-data-guard.sh`
  (unchanged), `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The rule is the rule that an agent never uses the user's personal data (`smith-subagents/SKILL.md`); the decision of this module does not change.
- The module names no Claude Code file, folder or variable and no pi API.

## Open questions

None.

## Out of scope

- A change of what the rule forbids.
