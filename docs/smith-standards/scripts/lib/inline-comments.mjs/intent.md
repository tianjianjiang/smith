# Intent: a harness-neutral core for inline-comment-lint

## Problem

Whether the text an edit adds to a file of a known language adds comment blocks is decided inside a Claude Code hook script, beside the code that reads
the hook's input and writes its output. Pi has no such hook, so the same rule
cannot be applied there from the same code.

## Proposed outcome

- `smith-standards/scripts/lib/inline-comments.mjs` decides it and knows no harness.
- The Claude Code hook `smith-standards/scripts/inline-comment-lint.mjs` is an adapter over it, with the same output as before.
- A pi extension, `smith-ctx-pi/scripts/inline-comment-lint.mjs`, is a second adapter.

## Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-standards/scripts/lib/inline-comments.mjs` (new), `smith-standards/scripts/inline-comment-lint.mjs`, `tests/smith-standards/scripts/inline-comment-lint.sh` (unchanged), `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The rule is the inline comment rule of `smith-standards/SKILL.md`; the decision does not change.
- The module names no Claude Code file, folder or variable and no pi API.

## Open questions

None.

## Out of scope

- A change of what the rule says.
