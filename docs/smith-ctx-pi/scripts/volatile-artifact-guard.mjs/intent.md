# Intent: volatile-artifact-guard for pi

## Problem

Claude Code runs `volatile-artifact-guard` as a hook; in pi nothing watches files written under `/tmp`, `/private/tmp` or the Downloads folder in the session.

## Proposed outcome

- A pi extension judges it at `agent_before_settle` through the core `smith-removal/scripts/lib/volatile-paths.mjs` and tells the agent or the user.

## Affected users and systems

- People who run pi with the extension installed, and their agents.
- `smith-ctx-pi/scripts/volatile-artifact-guard.mjs` (new), `tests/smith-ctx-pi/scripts/volatile-artifact-guard.sh` (new), `smith-ctx-pi/SKILL.md` and `smith-ctx-pi/references/EXTENSIONS.md`.

## Constraints

- The extension names no Claude Code folder, file, variable or command.
- Installation is not part of this change.

## Open questions

None.

## Out of scope

- Installing the extension.
