# Intent: the flag-removal hint of the session-clear hook

Status: proposed on 2026-12-06.

## Problem

At `/clear`, `smith-ctx-claude/scripts/on-session-clear.sh` offers
checkpoint flags that belong to this repository but were not consumed. For
a chosen flag it tells the agent to run
`/usr/bin/trash "«plans folder»/.pending-memory-restore-«flag»"`. That
command cannot work in two cases:

- The folder path in the hint is a display copy, cut at 300 characters and
  stripped of control characters (`_mr_clean` and `_mr_plans_shown` in the
  script). When the real path is longer or holds such characters, the
  printed path names no existing folder, so the command moves nothing.
- `/usr/bin/trash` exists on macOS 15 and later only
  (`smith-undoable/SKILL.md`, "Limits"). Elsewhere the command fails.

The flag then stays in the plans folder, and the agent has no working way
to remove it.

## Proposed outcome

- A hint names a command only when that command can work: the path in it
  is the real path, and the program it runs exists.
- Where the path cannot be printed in full, the hint gives no command and
  asks for the flag to be moved out of the plans folder.
- Where `/usr/bin/trash` is absent, the hint gives a move into a scratch
  folder made with `mktemp -d`, the fallback `smith-undoable/SKILL.md`
  names.

## Affected users and systems

- Agents that receive the `/clear` directive from the hook, and the people
  who follow it, on macOS and on Linux.
- `smith-ctx-claude/scripts/on-session-clear.sh` and its test,
  `smith-ctx-claude/scripts/test-inject-plan.sh`.

## Constraints

- No erasing command: a flag is moved or sent to the Trash
  (`smith-undoable/SKILL.md`).
- A move must not overwrite (`mv -n`).
- The wording of the hint stays one line of the existing directive.
- Only the hint changes; flag scanning, offering and consumption stay as
  they are.

## Open questions

None.

## Out of scope

- The other sentences of `on-session-clear.sh` that print
  `${_mr_plans_shown}`. They name a folder for reading, not a command to
  run.
- A Trash command for platforms other than macOS.
