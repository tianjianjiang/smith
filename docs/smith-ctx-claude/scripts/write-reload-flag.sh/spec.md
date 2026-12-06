# Spec: the failure branch of write-reload-flag.sh

> The code is `smith-ctx-claude/scripts/write-reload-flag.sh`; the test is
> `smith-ctx-claude/scripts/tests/write-reload-flag.test.sh`. The decision is
> `adr/2026-12-06-test-failure-branch.md`.

## §flag-written

**EARS**: When the temp file is written and renamed, the script shall print
`Wrote reload flag`, exit 0, and leave one flag with the label on line 4 and
no `.mr-tmp.*` in the plans folder.

**GWT**:
- Given a sandbox plans folder and a working `mv`
- When the script runs with a label
- Then one `.pending-memory-restore-*` file holds the label on line 4, and
  `Wrote reload flag` is printed

## §rename-fails

**EARS**: If the rename into a `.pending-memory-restore-*` name fails, then the
script shall print `Error: cannot write reload flag`, print no success line,
exit 1, create no flag, and move the temp file out of the plans folder.

**GWT**:
- Given a `mv` that fails for a `.pending-memory-restore-*` destination
- When the script runs
- Then the exit status is 1, the error line is printed, no new flag exists
  and no `.mr-tmp.*` is left

## §rename-and-temp-fail

**EARS**: If the rename fails and `mktemp -d` fails too, then the script shall
still exit 1 with the error line, and the temp file shall stay in the plans
folder under a name that does not match the flag scan.

**GWT**:
- Given a failing rename and a `mktemp` that fails for `-d`
- When the script runs
- Then the exit status is 1, one `.mr-tmp.*` file stays, and no new flag exists
