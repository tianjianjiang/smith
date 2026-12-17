# Intent: a harness-neutral core for context-warning

## Problem

Which band a context usage belongs to is decided inside a Claude Code hook script, beside the code that reads
the hook's input and writes its output. Pi has no such hook, so the same rule
cannot be applied there from the same code.

## Proposed outcome

- `smith-ctx/scripts/lib/context-warning.mjs` decides it and knows no harness.
- The Claude Code hook `smith-ctx-claude/scripts/context-warning.sh` is an adapter over it, with the same output as before.
- A pi extension, `smith-ctx-pi/scripts/context-warning.mjs`, is a second adapter.

## Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-ctx/scripts/lib/context-warning.mjs` (new), `smith-ctx-claude/scripts/context-warning.sh`, `tests/smith-ctx-claude/scripts/context-warning.sh` (unchanged), `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The rule is the context thresholds of `smith-ctx/SKILL.md`; the decision does not change.
- The module names no Claude Code file, folder or variable and no pi API.

## Open questions

None.

## Out of scope

- A change of what the rule says.
