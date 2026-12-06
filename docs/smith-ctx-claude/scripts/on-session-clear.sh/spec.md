# Spec: the flag-removal hint of the session-clear hook

> The why is in `intent.md`; the decisions are in `adr/`. The code is
> `smith-ctx-claude/scripts/on-session-clear.sh`, the notes block that
> follows the "same repository, selectable" rows; the tests are in
> `smith-ctx-claude/scripts/test-inject-plan.sh` (Tests 70, 70b, 70c).

Terms: the displayed folder is `_mr_plans_shown`, the folder as the hook
prints it; the real folder is `PLANS_DIR`. The trash program is
`/usr/bin/trash`.

## §hint-trash

**EARS**: Where the displayed folder equals the real folder and the trash
program is executable, the hook shall give the command
`/usr/bin/trash "«folder»/.pending-memory-restore-«flag»"`.

**GWT**:
- Given a selectable flag in a plans folder whose displayed form equals
  its real path, and an executable trash program
- When the hook runs at `/clear`
- Then its output holds `/usr/bin/trash` with the flag's path, and the
  flag file is still on disk (Test 70).

## §hint-long-path

**EARS**: If the displayed folder differs from the real folder, then the
hook shall give no command for the flag and shall ask for the flag to be
moved out of the plans folder.

**GWT**:
- Given a selectable flag in a plans folder whose real path is longer
  than 300 characters
- When the hook runs at `/clear`
- Then its output names the flag, says the path is too long to print, holds
  no `/usr/bin/trash`, and the flag file is still on disk (Test 70b).

## §hint-no-trash

**EARS**: If the displayed folder equals the real folder and the trash
program is not executable, then the hook shall give a `mv -n` command that
moves the flag into a folder made with `mktemp -d`.

**GWT**:
- Given a selectable flag in a plans folder whose displayed form equals
  its real path, and no executable trash program
- When the hook runs at `/clear`
- Then its output holds `mv -n` with the flag's path and `mktemp -d`,
  holds no `/usr/bin/trash`, and the flag file is still on disk
  (Test 70c).
