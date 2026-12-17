# Intent: a harness-neutral core for coined-shorthand-lint

## Problem

Whether the text an edit adds holds meaningless coined labels such as `T1` and `T2` is decided inside a Claude Code hook script, beside the code that reads
the hook's input and writes its output. Pi has no such hook, so the same rule
cannot be applied there from the same code.

## Proposed outcome

- `smith-standards/scripts/lib/coined-shorthand.mjs` decides it and knows no harness.
- The Claude Code hook `smith-ctx-claude/scripts/coined-shorthand-lint.mjs` is an adapter over it, with the same output as before.
- A pi extension, `smith-ctx-pi/scripts/coined-shorthand-lint.mjs`, is a second adapter.

## Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-standards/scripts/lib/coined-shorthand.mjs` (new), `smith-ctx-claude/scripts/coined-shorthand-lint.mjs`, `tests/smith-ctx-claude/scripts/coined-shorthand-lint.sh` (unchanged), `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The rule is the rule of `smith-standards/SKILL.md` that a term the field already uses replaces a coined one; the decision does not change.
- The module names no Claude Code file, folder or variable and no pi API.

## Open questions

None.

## Out of scope

- A change of what the rule says.
