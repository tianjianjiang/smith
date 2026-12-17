# Intent: a harness-neutral core for skill-load-gate

## Problem

The decision whether a tool call is a governed action whose skill is not loaded lives inside a Claude Code hook script, next to the
code that reads the hook's JSON input and writes its output. Pi has no such
hook, so the same rule cannot be enforced there from the same code.

## Proposed outcome

- `smith-guidance/scripts/lib/skill-gate.mjs` makes that decision and says what to do instead; it knows no
  harness.
- The Claude Code hook `smith-ctx-claude/scripts/skill-load-gate.mjs` becomes an adapter over it, with the same
  decisions and reasons as before.
- A pi extension, `smith-ctx-pi/scripts/skill-load-gate.mjs`
  (`docs/smith-ctx-pi/scripts/skill-load-gate.mjs/`), is a second adapter.

## Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-guidance/scripts/lib/skill-gate.mjs` (new), `smith-ctx-claude/scripts/skill-load-gate.mjs` (adapter), `tests/smith-ctx-claude/scripts/skill-load-gate.sh`
  (unchanged), `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The rule is the table `smith-guidance/skill-gate.json`, which moved there from `smith-ctx-claude/` and gained per-harness fields; the decision of this module does not change.
- The module names no Claude Code file, folder or variable and no pi API.

## Open questions

None.

## Out of scope

- A change of what the rule forbids.
