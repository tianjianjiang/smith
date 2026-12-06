# Intent: the failure branch of write-reload-flag.sh is tested

## Problem

`smith-ctx-claude/scripts/write-reload-flag.sh` writes the reload flag in two
steps: a temp file, then a rename into place. If either step fails, the script
prints an error, moves the temp file out of the plans folder and exits 1. No
test runs that branch. The success path is run by
`smith-ctx-claude/scripts/test-inject-plan.sh`, which the runner does not find,
and `smith-checkpoint/scripts/tests/write-checkpoint.test.sh` replaces the
script by a stub. The branch was checked once by hand only.

## Proposed outcome

- A test in the runner's folder fails the rename for a
  `.pending-memory-restore-*` destination and checks: exit 1, the error line, no
  success line, no new flag, no `.mr-tmp.*` left in the plans folder.
- A second case fails `mktemp -d` as well and checks that the temp file then
  stays under a name the flag scan does not match.

## Affected users and systems

Anyone who changes this script or the helpers it uses; the `/clear` restore
that reads the flag.

## Constraints

- The test uses a stand-in `mv` on `PATH` and a sandbox `CLAUDE_CONFIG_DIR`; it
  erases nothing and writes only under a `mktemp -d` folder.
- The script itself does not change.

## Open questions

- None.

## Out of scope

- The wording of the error line.
- Whether a failed run should leave `.mr-tmp.*` behind when `mktemp -d` also
  fails; the test pins the present behaviour, that the sweep in
  `smith-ctx-claude/scripts/on-session-clear.sh` covers it.
