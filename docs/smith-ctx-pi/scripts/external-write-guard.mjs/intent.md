# Intent: external-write-guard for pi

Status: proposed on 2026-12-09.

## Problem

The external-write guard exists for Claude Code only
(`smith-ctx-claude/scripts/external-write-guard.mjs`). In pi, an agent can
post a comment, a review or a ticket without the user having seen the
payload.

## Proposed outcome

- A pi extension puts each external write to the user in pi's own
  confirmation dialog, with the payload preview in the dialog, and lets the
  call run only on a yes.
- Where pi has no dialog to show, the write does not run.
- The decision of what is an external write and what its payload is comes
  from the harness-neutral core that the Claude Code adapter also uses; see
  `docs/smith-ctx-claude/scripts/external-write-guard.mjs/`.

## Affected users and systems

- People who run pi with the extension installed, and the agents they run.
- `smith-ctx-pi/scripts/external-write-guard.mjs`, its test
  `tests/smith-ctx-pi/scripts/external-write-guard.sh`, and
  `smith-ctx-pi/references/EXTENSIONS.md`.

## Constraints

- An external write needs its payload shown and an explicit yes
  (`smith-guidance/SKILL.md`, "External writes").
- The extension depends on no file of `smith-ctx-claude`.
- The extension is loaded by an absolute path in the user-level pi settings
  or by `pi -e`: pi's discovery does not load a `.mjs` file, and a
  project-local setting applies only after the project is trusted.
- Installation and registration are not part of this change; no file under
  the user's pi folder is edited.

## Out of scope

- Installing or registering the extension.
- A typed-command check for the reply `fixed in «SHA»`: pi passes none, so
  that reply goes through the dialog.
- Other guards.

## Addition of 2026-12-18

In an Orca worker's session the question goes to the worker's coordinator and
not to a dialog; see `lib/coordinator-ask.mjs/intent.md`.
