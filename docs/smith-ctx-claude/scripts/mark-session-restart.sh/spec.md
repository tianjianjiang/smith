# Spec: the failure branches of mark-session-restart.sh

> The code is `smith-ctx-claude/scripts/mark-session-restart.sh`; the test is
> `smith-ctx-claude/scripts/tests/mark-session-restart.test.sh`.

## §marker-written

**EARS**: When the source is `clear` and the writes succeed, the script shall
exit 0 and leave one `.session-restart-*` marker, the `.sr-hook-installed`
sentinel and no `.sr-tmp.*`.

**GWT**:
- Given a sandbox plans folder
- When the hook runs with `{"source":"clear","cwd":"«dir»"}`
- Then a marker and the sentinel exist and no `.sr-tmp.*` is left

## §marker-rename-fails

**EARS**: If the rename into the marker name fails, then the script shall print
`Error: cannot write session-restart marker`, exit 1, write no marker, and move
the temp file out of the plans folder; if `mktemp -d` fails as well, the temp
file shall stay.

**GWT**:
- Given a `mv` that fails for a `.session-restart-*` destination
- When the hook runs
- Then the exit status is 1, the error line is printed, no marker exists and no
  `.sr-tmp.*` is left
- And with a `mktemp` that also fails for `-d`, one `.sr-tmp.*` stays

## §sentinel-rename-fails

**EARS**: If the rename into `.sr-hook-installed` fails, then the script shall
exit 0, keep the marker, write no sentinel, and move the sentinel's temp file
out of the plans folder.

**GWT**:
- Given a `mv` that fails for the `.sr-hook-installed` destination
- When the hook runs
- Then the exit status is 0, the marker exists, no sentinel exists and no
  `.sr-tmp.*` is left
