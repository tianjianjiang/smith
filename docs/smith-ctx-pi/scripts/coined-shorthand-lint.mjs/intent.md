# Intent: coined-shorthand-lint for pi

## Problem

Claude Code runs `coined-shorthand-lint` as a hook; in pi nothing tells the agent about an edit or a write that adds two or more coined labels.

## Proposed outcome

- A pi extension judges `write` and `edit` calls through the core `smith-standards/scripts/lib/coined-shorthand.mjs` and adds the core's message to the result of the call, as a text block after the original content.
- The advisory never blocks and opens no dialog; it works with and without a UI.

## Affected users and systems

- People who run pi with the extension installed, and their agents.
- `smith-ctx-pi/scripts/coined-shorthand-lint.mjs` (new), `tests/smith-ctx-pi/scripts/coined-shorthand-lint.sh` (new), `smith-ctx-pi/SKILL.md` and `smith-ctx-pi/references/EXTENSIONS.md`.

## Constraints

- The extension names no Claude Code folder, file or variable.
- Installation is not part of this change.

## Open questions

None.

## Out of scope

- Installing the extension.
