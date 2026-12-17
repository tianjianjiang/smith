# Intent: a harness-neutral core for skill-claim-lint

## Problem

Whether the last message says `using @skill` for a skill that is not loaded is decided inside a Claude Code hook script, beside the code that reads
the hook's input and writes its output. Pi has no such hook, so the same rule
cannot be applied there from the same code.

## Proposed outcome

- `smith-skills/scripts/lib/skill-claims.mjs` decides it and knows no harness.
- The Claude Code hook `smith-ctx-claude/scripts/skill-claim-lint.mjs` is an adapter over it, with the same output as before.
- A pi extension, `smith-ctx-pi/scripts/skill-claim-lint.mjs`, is a second adapter.

## Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-skills/scripts/lib/skill-claims.mjs` (new), `smith-ctx-claude/scripts/skill-claim-lint.mjs`, `tests/smith-ctx-claude/scripts/skill-claim-lint.sh` (unchanged), `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The rule is the notification format of `smith-skills/SKILL.md`; the decision does not change.
- The module names no Claude Code file, folder or variable and no pi API.

## Open questions

None.

## Out of scope

- A change of what the rule says.
