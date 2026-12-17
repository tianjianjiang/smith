# Intent: context-warning for pi

## Problem

Claude Code runs `context-warning` as a hook; in pi nothing watches a context usage of the session at or over the warning percentage.

## Proposed outcome

- A pi extension judges it at `before_agent_start` through the core `smith-ctx/scripts/lib/context-warning.mjs` and tells the agent or the user.

## Affected users and systems

- People who run pi with the extension installed, and their agents.
- `smith-ctx-pi/scripts/context-warning.mjs` (new), `tests/smith-ctx-pi/scripts/context-warning.sh` (new), `smith-ctx-pi/SKILL.md` and `smith-ctx-pi/references/EXTENSIONS.md`.

## Constraints

- The extension names no Claude Code folder, file, variable or command.
- Installation is not part of this change.

## Open questions

None.

## Out of scope

- Installing the extension.
