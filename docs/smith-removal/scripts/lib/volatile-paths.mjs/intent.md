# Intent: a harness-neutral core for volatile-artifact-guard

## Problem

Whether a write by a tool or by a shell command lands under a path that is deleted without warning is decided inside a Claude Code hook script, beside the code that reads
the hook's input and writes its output. Pi has no such hook, so the same rule
cannot be applied there from the same code.

## Proposed outcome

- `smith-removal/scripts/lib/volatile-paths.mjs` decides it and knows no harness.
- The Claude Code hook `smith-ctx-claude/scripts/volatile-artifact-guard.mjs` is an adapter over it, with the same output as before.
- A pi extension, `smith-ctx-pi/scripts/volatile-artifact-guard.mjs`, is a second adapter.

## Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-removal/scripts/lib/volatile-paths.mjs` (new), `smith-ctx-claude/scripts/volatile-artifact-guard.mjs`, `tests/smith-ctx-claude/scripts/volatile-artifact-guard.sh` (unchanged), `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The rule is the rule of `smith-removal/SKILL.md` that operations are undoable and evidence lives in a permanent place; the decision does not change.
- The module names no Claude Code file, folder or variable and no pi API.

## Open questions

None.

## Out of scope

- A change of what the rule says.
