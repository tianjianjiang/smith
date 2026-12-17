# Intent: a harness-neutral core for coderabbit-status-check

## Problem

Whether a shell command ran a CodeRabbit review in agent mode, whose output has to be checked before it is trusted is decided inside a Claude Code hook script, beside the code that reads
the hook's input and writes its output. Pi has no such hook, so the same rule
cannot be applied there from the same code.

## Proposed outcome

- `smith-gh-pr/scripts/lib/coderabbit-status.mjs` decides it and knows no harness.
- The Claude Code hook `smith-ctx-claude/scripts/coderabbit-status-check.mjs` is an adapter over it, with the same output as before.
- A pi extension, `smith-ctx-pi/scripts/coderabbit-status-check.mjs`, is a second adapter.

## Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-gh-pr/scripts/lib/coderabbit-status.mjs` (new), `smith-ctx-claude/scripts/coderabbit-status-check.mjs`, `tests/smith-ctx-claude/scripts/coderabbit-status-check.sh` (unchanged), `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The rule is the rule of `smith-gh-pr/SKILL.md` that CodeRabbit fails open; the decision does not change.
- The module names no Claude Code file, folder or variable and no pi API.

## Open questions

None.

## Out of scope

- A change of what the rule says.
