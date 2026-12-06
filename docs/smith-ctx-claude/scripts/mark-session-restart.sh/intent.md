# Intent: the failure branches of mark-session-restart.sh are tested

## Problem

`smith-ctx-claude/scripts/mark-session-restart.sh` records that a conversation
restarted. It has two branches that handle a failed rename: the marker rename
(exit 1 with an error line) and the sentinel rename (exit 0 after moving the
temp file away). No test runs either. `smith-ctx-claude/scripts/test-inject-plan.sh`
runs the script on success paths only, and the runner does not find that file.

## Proposed outcome

- A test in the runner's folder fails each rename in turn and checks the exit
  status, the error line, and that no `.sr-tmp.*` is left in the plans folder.
- A case with `mktemp -d` failing too checks that the temp file then stays.

## Affected users and systems

Anyone who changes this script; the gate that reads the marker.

## Constraints

- The test uses a stand-in `mv` on `PATH` and a sandbox `CLAUDE_CONFIG_DIR`; it
  erases nothing.
- The script itself does not change.

## Open questions

- None.

## Out of scope

- Whether the sentinel failure should change the exit status: the script ends
  with an explicit `exit 0` and sets no `set -e`, and the test pins that.
