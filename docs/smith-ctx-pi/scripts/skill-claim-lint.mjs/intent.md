# Intent: skill-claim-lint for pi

## Problem

Claude Code runs `skill-claim-lint` as a hook; in pi nothing watches a last message that says `using @skill` for a skill of this repository that is not loaded.

## Proposed outcome

- A pi extension judges it at `agent_before_settle` through the core `smith-skills/scripts/lib/skill-claims.mjs` and tells the agent or the user.

## Affected users and systems

- People who run pi with the extension installed, and their agents.
- `smith-ctx-pi/scripts/skill-claim-lint.mjs` (new), `tests/smith-ctx-pi/scripts/skill-claim-lint.sh` (new), `smith-ctx-pi/SKILL.md` and `smith-ctx-pi/references/EXTENSIONS.md`.

## Constraints

- The extension names no Claude Code folder, file, variable or command.
- Installation is not part of this change.

## Open questions

None.

## Out of scope

- Installing the extension.
