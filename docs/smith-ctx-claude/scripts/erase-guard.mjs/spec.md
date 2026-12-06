# Spec: erase-guard discard forms

> The why is in `intent.md`; the decisions are in `adr/`. The code is
> `smith-ctx-claude/scripts/erase-guard.mjs`; the tests are
> `smith-ctx-claude/scripts/tests/erase-guard.test.sh`, reading
> `smith-ctx-claude/scripts/tests/fixtures/erase-guard/commands.tsv` and
> `deeply-wrapped.tsv`. The case names below are rows of those files.

## §reset-hard

**EARS**: When a simple command is `git reset` with `--hard`, the hook shall
deny it and name `git reset --hard`.

**GWT**:
- Given the command `git reset --hard HEAD~1`
- When the hook reads it
- Then it denies, and the reason names `git reset --hard`.

## §reset-spared

**EARS**: While `git reset` has no `--hard`, the hook shall stay silent.

**GWT**:
- Given the commands `git reset`, `git reset --soft HEAD~1` and
  `git reset HEAD notes.txt`
- When the hook reads each
- Then it stays silent for each.

## §checkout-discard

**EARS**: When a simple command is `git checkout` with a path after `--`,
with `.` as an argument, or with `-f` or `--force`, the hook shall deny it
and name `git checkout --`.

**GWT**:
- Given the commands `git checkout -- notes.txt`, `git checkout HEAD -- a b`,
  `git checkout .` and `git checkout -f main`
- When the hook reads each
- Then it denies each, and the reason names `git checkout --`.

## §checkout-spared

**EARS**: While `git checkout` switches or creates a branch and gives no
path after `--`, no `.` and no force option, the hook shall stay silent.

**GWT**:
- Given the commands `git checkout main`, `git checkout -b feat/x` and
  `git checkout main --`
- When the hook reads each
- Then it stays silent for each.

## §stash-discard

**EARS**: When a simple command is `git stash` whose first non-option
argument is `drop` or `clear`, the hook shall deny it and name
`git stash drop` or `git stash clear`.

**GWT**:
- Given the commands `git stash drop` and `git stash clear`
- When the hook reads each
- Then it denies each, and the reason names the form.

## §stash-spared

**EARS**: While `git stash` has another subcommand or none, the hook shall
stay silent.

**GWT**:
- Given the commands `git stash`, `git stash push -m wip`, `git stash list`
  and `git stash pop`
- When the hook reads each
- Then it stays silent for each.

## §git-options-before

**EARS**: When an option that takes a value precedes the git subcommand,
the hook shall judge the subcommand that follows it.

**GWT**:
- Given the commands `git -C ../other reset --hard` and
  `git -c core.editor=true stash drop`
- When the hook reads each
- Then it denies each.

## §discard-reason

**EARS**: When the hook denies `git reset --hard`, `git checkout --`,
`git stash drop` or `git stash clear`, its reason shall say to keep the
work with a commit or a stash and to apply a stash entry, and shall not
tell the agent to move or trash a path; when it denies any other form, the
reason shall keep naming a move and `/usr/bin/trash`.

**GWT**:
- Given the command `git stash drop`
- When the hook reads it
- Then the reason holds `commit it, or save it with git stash push` and
  `git stash apply`, and holds no `/usr/bin/trash`.
- Given the command `rm a.txt && git reset --hard`
- When the hook reads it
- Then the reason holds both the move or trash advice and the keep-the-work
  advice.

## §truncate

**EARS**: When a simple command runs `truncate`, the hook shall deny it and
name `truncate`.

**GWT**:
- Given the command `truncate -s 0 notes.txt`
- When the hook reads it
- Then it denies, and the reason names `truncate`.

## §truncate-lookup

**EARS**: While `truncate` appears only as an argument or in a lookup after
`if`, the hook shall stay silent.

**GWT**:
- Given the commands `echo truncate` and
  `if command -v truncate > /dev/null; then echo found; fi`
- When the hook reads each
- Then it stays silent for each.

## §deep-wrap

**EARS**: If a command is wrapped too deeply to scan and names `truncate`,
`reset`, `stash` or `checkout`, then the hook shall deny it and say why.

**GWT**:
- Given `git reset --hard` wrapped in ten levels of `sh -c`
- When the hook reads it
- Then it denies and the reason says the command is wrapped too deeply.

## §lookup-limitation

**EARS**: When `command -v rm` starts a command, the hook shall deny it and
its reason shall name `type «name»` and `which «name»`.

**GWT**:
- Given the command `command -v rm`
- When the hook reads it
- Then it denies and the reason holds `use type «name» or which «name»`
  (existing row "command -v lookup that starts a command").

## §allowlist

**EARS**: The erase scan shall pass on `erase-guard.mjs` while each line of
it that names an eraser has an entry in
`smith-ctx-claude/scripts/tests/erasing-calls.allowlist`.

**GWT**:
- Given the changed `erase-guard.mjs`
- When `smith-ctx-claude/scripts/tests/erasing-calls.test.sh` runs
- Then it passes.
