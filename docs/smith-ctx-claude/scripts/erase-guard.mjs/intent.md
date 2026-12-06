# Intent: erase-guard discard forms

Status: proposed on 2026-12-06.

## Problem

`smith-ctx-claude/scripts/erase-guard.mjs` denies Bash commands that erase
files: `rm`, `unlink`, `shred`, `find -delete`, `git rm -f`, `git clean -f`
and `claude rm` with a discarding flag. The repository's rule is that every
operation must be undoable and that only a move or `/usr/bin/trash` erases
(`smith-undoable/SKILL.md`). Four git commands and one program lose work
the same way and pass the hook:

- `git reset --hard` discards uncommitted changes.
- `git checkout -- «path»` and `git checkout .` discard uncommitted changes
  to files.
- `git stash drop` and `git stash clear` remove stashed work.
- `truncate` empties a file.

## Proposed outcome

- The hook denies those forms by command word and argument shape, with a
  deny reason that names the form.
- A branch switch, a mixed or soft reset, `git stash push`, `list` and
  `pop`, and a lookup such as `type truncate` stay allowed.
- Both the pending decision on the scan scope and the known limitation of
  `command -v rm` are recorded as decisions, in `adr/`.

## Affected users and systems

- Agents that run Bash under Claude Code with this hook registered, and the
  people who read its deny reasons.
- `smith-ctx-claude/scripts/erase-guard.mjs`, its test
  `smith-ctx-claude/scripts/tests/erase-guard.test.sh` with the cases in
  `smith-ctx-claude/scripts/tests/fixtures/erase-guard/`, the erase scan
  allowlist `smith-ctx-claude/scripts/tests/erasing-calls.allowlist`, and
  `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- No erasing command is used to build or test this (`smith-undoable/SKILL.md`).
- The shared tokenizer `smith-git/scripts/lib/git-command-tokenizer.mjs`
  stays as it is.
- Registration of the hook in `settings.json` is a separate matter and is
  not part of this change.

## Open questions

- Overwrite and truncation by a shell redirect (`: > «path»`): no ruling
  says whether to deny it. A redirect is in almost every command, so denying
  it needs its own design.
- A move across file systems copies and then erases the source: no ruling
  says whether the hook should treat `mv` across devices as an eraser.
- `git restore` discards work like `git checkout --`; this change leaves it
  allowed because no ruling names it.

## Out of scope

- Value-taking git options (`git clean -e «pattern»`, `--exclude`,
  `--pathspec-from-file`): already handled. `GIT_FLAGS_WITHOUT_A_VALUE` in
  `erase-guard.mjs` makes an unknown flag fail closed, and
  `smith-ctx-claude/scripts/tests/fixtures/erase-guard/commands.tsv` holds
  cases for each (for example "git clean dry run beside an exclude" and
  "git rm --cached taken as a pathspec file").
- The `command -v rm` false denial: kept as a known limitation. The deny
  reason already says `use type «name» or which «name»`
  (`UNDOABLE_ALTERNATIVE` in `erase-guard.mjs`), the limitation is written
  in `smith-ctx-claude/references/HOOKS.md` ("Known limitations" of
  erase-guard), and `commands.tsv` holds the case "command -v lookup that
  starts a command". See `adr/2026-11-25-command-word-denial.md`.
- The erase scan scope and the allowlist entry for `rework-census.test.sh`:
  implemented before this change (#410, #412); only the record is added.
- A tokenizer change or a `Map` for the prefix options with a word value in
  `smith-git/scripts/lib/git-command-tokenizer.mjs`: a different subject.
