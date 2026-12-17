# Intent: a harness-neutral core for skill-lint

## Problem

Whether a `SKILL.md` breaks the rules of frontmatter, fences and point-in-time content is decided inside a Claude Code hook script, beside the code that reads
the hook's input and writes its output. Pi has no such hook, so the same rule
cannot be applied there from the same code.

## Proposed outcome

- `smith-skills/scripts/lib/skill-lint.mjs` decides it and knows no harness.
- The Claude Code hook `smith-ctx-claude/scripts/skill-lint.mjs` is an adapter over it, with the same output as before.
- A pi extension, `smith-ctx-pi/scripts/skill-lint.mjs`, is a second adapter.

## Affected users and systems

- People who run Claude Code or pi with the guard installed, and their agents.
- `smith-skills/scripts/lib/skill-lint.mjs` (new), `smith-ctx-claude/scripts/skill-lint.mjs`, `tests/smith-ctx-claude/scripts/skill-lint.sh` (unchanged), `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The rule is the rules of `smith-skills/SKILL.md`; the decision does not change.
- The module names no Claude Code file, folder or variable and no pi API.

## Open questions

None.

## Out of scope

- A change of what the rule says.
