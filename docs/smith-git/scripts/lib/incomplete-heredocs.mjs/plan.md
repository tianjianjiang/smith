# Plan: incomplete-heredocs core

> What is asked for, in `intent.md`; what must hold, in `spec.md`.

## Files that change

- `smith-git/scripts/lib/shell-scan.mjs`: `shellStructure` records the
  heredocs it meets; new export `hereDocumentsIn`. Other exports unchanged.
- `smith-git/scripts/lib/incomplete-heredocs.mjs` (new): `judgeHeredocs`.
- `smith-ctx-pi/scripts/heredoc-guard.mjs`, `smith-ctx-claude/scripts/heredoc-guard.mjs` (new).
- `tests/smith-git/scripts/lib/incomplete-heredocs.sh`,
  `tests/smith-ctx-pi/scripts/heredoc-guard.sh`,
  `tests/smith-ctx-claude/scripts/heredoc-guard.sh`,
  `tools/test/fixtures/smith-git/scripts/lib/incomplete-heredocs/commands.tsv`,
  `tools/test/helpers/heredoc-cases.sh` (new).
- `smith-ctx-pi/SKILL.md`, `smith-ctx-claude/SKILL.md`, `smith-ctx-orca/SKILL.md`:
  one sentence each. `smith-ctx-pi/references/EXTENSIONS.md` and
  `smith-ctx-claude/references/HOOKS.md`: the guard and the evidence.
- `docs/smith-git/scripts/lib/incomplete-heredocs.mjs/`,
  `docs/smith-ctx-pi/scripts/heredoc-guard.mjs/`,
  `docs/smith-ctx-claude/scripts/heredoc-guard.mjs/`: these documents.

## Order of work

1. Commit these documents.
2. Write the three tests and the table; run them; they fail.
3. Extend `shell-scan.mjs`; write the core; write the two adapters.
4. Write the sentences and the sections of `EXTENSIONS.md` and `HOOKS.md`.
5. Run the tests of the callers of `shell-scan.mjs`.

## Risks

- `shell-scan.mjs` is read by many guards; the change adds a field and keeps
  the old return of an unterminated heredoc (the body is not set aside). The
  existing tests of its callers run.
- A shift written with a variable and spaces could read as a heredoc; the
  arithmetic cases of the table cover `$(( x << y ))` and `(( x << y ))`.
- A `bash -c '…'` string is not scanned; the heredoc there is not judged.

## Proof

- `sh tests/smith-git/scripts/lib/incomplete-heredocs.sh` prints
  `PASS: incomplete-heredocs`; before the module exists it fails.
- `sh tests/smith-ctx-pi/scripts/heredoc-guard.sh` prints `PASS: pi heredoc-guard; pi loads it`.
- `sh tests/smith-ctx-claude/scripts/heredoc-guard.sh` prints `PASS: claude heredoc-guard`.
- `sh tests/smith-git/scripts/lib/shell-scan.sh` and the tests of the guards
  that read `shell-scan.mjs` print `PASS` as before.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.
