# Spec: the flag-removal hint of the session-clear hook

> The why is in `intent.md`; the decisions are in `adr/`. The code is
> `smith-ctx-claude/scripts/on-session-clear.sh`, the notes block that
> follows the "same repository, selectable" rows; the tests are in
> `tests/smith-ctx-claude/scripts/inject-plan.sh` (Tests 70, 70b, 70c, 70d).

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

## §bare-resume-ask

**EARS**: Where the hook lists two or more plans and no checkpoint flag
was restored, the hook shall tell the agent to ask, with
`AskUserQuestion`, which plan to resume when the first message only asks
to resume, and to pick none of them.

**GWT**:
- Given a working directory with no checkpoint flag and two plans in the
  plans folder
- When the hook runs at `/clear`
- Then its output lists both plans, holds `AskUserQuestion` and the rule
  for a message that only asks to resume, and `Signal: fresh-start`
  (Test 219).

## §bare-resume-headless

**EARS**: Where the agent cannot ask, the hook shall tell the agent to
list the plans and resume none.

**GWT**:
- Given the same directory and plans as §bare-resume-ask
- When the hook runs at `/clear`
- Then its output holds the instruction to list the plans and resume none
  when no question can be asked (Test 219).

## §bare-resume-single

**EARS**: Where the hook lists fewer than two plans, the hook shall not
give the rule for a bare resume.

**GWT**:
- Given a working directory with no checkpoint flag and one plan
- When the hook runs at `/clear`
- Then its output lists the plan and holds no `AskUserQuestion`
  (Test 220).

## §set-aside-reported

**EARS**: When the hook has renamed one or more files to `.set-aside.*` names
because no temporary folder could be made, its report shall say how many files
counted as removed, swept or consumed were renamed, that they are in the plans
folder, and that no scan reads them; when none was renamed it shall not mention
`.set-aside.`.

**GWT**:
- Given an empty interrupted flag write older than seven days in the plans
  folder, and a `mktemp` that fails for `-d`
- When the hook runs at `/clear`
- Then the report holds `could NOT be moved to a temporary folder` and
  `.set-aside.*`, and the file is on disk under a `.set-aside.` name
- And with a working `mktemp` the report names no `.set-aside.`
- And the same holds for a flag of this directory older than 24 hours, which
  the report lists as consumed without restoring

The test is `smith-ctx-claude/scripts/tests/on-session-clear-set-aside.test.sh`.
The count comes from `SET_ASIDE_COUNT` of `lib-context.sh`; the decision is
`docs/smith-ctx-claude/scripts/lib-context.sh/adr/2026-12-06-count-set-aside.md`.

## §hint-scratch-folder

**EARS**: If the displayed folder equals the real folder and the trash
program is not executable, then the hook shall give the command
`d=$(mktemp -d) && mv -n "«folder»/.pending-memory-restore-«flag»" "$d/" && printf '%s\n' "$d"`,
the undo `mv -n "$d/.pending-memory-restore-«flag»" "«folder»/"`, and a note
that the operating system cleans that folder later.

**GWT**:
- Given a selectable flag in a plans folder whose displayed form equals
  its real path, and no executable trash program
- When the hook runs at `/clear`
- Then the decoded output holds the command, the undo and the note
  character for character, holds no `$(mktemp -d)/` and no
  `/usr/bin/trash`, and the flag file is still on disk (Test 70c, Test 70d).

## §hint-long-path-scratch

**EARS**: If the displayed folder differs from the real folder, then the hook
shall tell the agent that the scratch folder's path is to be printed and that
the flag is to be restored before the operating system cleans that folder,
and shall still give no command.

**GWT**:
- Given the flag and plans folder of §hint-long-path
- When the hook runs at `/clear`
- Then its output holds the print and restore instruction and no
  `mv -n` and no `/usr/bin/trash`, and the flag file is still on disk
  (Test 70b).
