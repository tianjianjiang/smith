# Intent: erase-guard discard forms

Status: proposed on 2026-12-06.

## Problem

`smith-ctx-claude/scripts/erase-guard.mjs` denies Bash commands that erase
files: `rm`, `unlink`, `shred`, `find -delete`, `git rm -f`, `git clean -f`
and `claude rm` with a discarding flag. The repository's rule is that every
operation must be undoable and that only a move or `/usr/bin/trash` erases
(`smith-removal/SKILL.md`). Four git commands and one program lose work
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
  `tests/smith-ctx-claude/scripts/erase-guard.sh` with the cases in
  `smith-ctx-claude/scripts/tests/fixtures/erase-guard/`, the erase scan
  allowlist `smith-ctx-claude/scripts/tests/erasing-calls.allowlist`, and
  `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- No erasing command is used to build or test this (`smith-removal/SKILL.md`).
- The shared tokenizer `smith-git/scripts/lib/git-command-tokenizer.mjs`
  stays as it is.
- Registration of the hook in `settings.json` is a separate matter and is
  not part of this change.

## Open questions

None.

## Added on 2026-12-08: restore and checkout of a path from HEAD

### Problem

Two more commands discard uncommitted work and still pass the hook:

- `git restore «path»` overwrites the working copy of a path with the
  committed or the staged version. `git restore --staged «path»` only
  unstages and loses nothing.
- `git checkout HEAD «path»` does the same as `git checkout HEAD -- «path»`,
  which the hook already denies, but without the `--`.

### Proposed outcome

- The hook denies `git restore` unless it only unstages (`--staged` without
  `--worktree`), and denies `git checkout HEAD «path»`.
- A shell redirect that empties a file (`: > «path»`) and a move across file
  systems stay allowed. The `find -name -delete` over-denial and the
  `command -v rm` denial stay as known limitations.
- The erase scan over tracked code counts the same two forms as erasing
  calls (`smith-ctx-claude/scripts/tests/erasing-calls.test.sh`).

### Where the list of denied commands lives

`smith-removal/SKILL.md` is the rule and is always loaded; it names no file
of the Claude Code harness. The guard and its test depend on the rule, never
the reverse. The list of denied commands lives only in
`smith-ctx-claude/references/HOOKS.md`, which says it enforces
`smith-removal/SKILL.md`.

## Out of scope

- Value-taking git options (`git clean -e «pattern»`, `--exclude`,
  `--pathspec-from-file`): already handled. `GIT_FLAGS_WITHOUT_A_VALUE` in
  `erase-guard.mjs` makes an unknown flag fail closed, and
  `tools/test/fixtures/smith-ctx-claude/scripts/erase-guard/commands.tsv` holds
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
