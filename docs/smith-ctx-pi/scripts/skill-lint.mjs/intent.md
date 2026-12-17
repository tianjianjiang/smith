# Intent: skill-lint for pi

## Problem

Claude Code runs `skill-lint` as a hook; in pi nothing tells the agent about a write of a skill file that breaks a rule.

## Proposed outcome

- A pi extension judges `write` and `edit` of a `SKILL.md` calls through the core `smith-skills/scripts/lib/skill-lint.mjs` and adds the core's message to the result of the call, as a text block after the original content.
- The advisory never blocks and opens no dialog; it works with and without a UI.

## Affected users and systems

- People who run pi with the extension installed, and their agents.
- `smith-ctx-pi/scripts/skill-lint.mjs` (new), `tests/smith-ctx-pi/scripts/skill-lint.sh` (new), `smith-ctx-pi/SKILL.md` and `smith-ctx-pi/references/EXTENSIONS.md`.

## Constraints

- The extension names no Claude Code folder, file or variable.
- Installation is not part of this change.

## Open questions

None.

## Out of scope

- Installing the extension.
