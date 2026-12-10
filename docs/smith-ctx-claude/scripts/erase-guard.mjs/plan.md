# Plan: erase-guard discard forms

> What is asked for, in `intent.md`; what must hold, in `spec.md`; the
> decisions, in `adr/`.

## Files that change

- `smith-ctx-claude/scripts/erase-guard.mjs`: `truncate` joins the erasing
  programs; a table of git discard forms next to `GIT_ERASING_FLAGS`; the
  deep-wrap word list.
- `tools/test/fixtures/smith-ctx-claude/scripts/erase-guard/commands.tsv` and
  `deeply-wrapped.tsv`: the cases of `spec.md`.
- `smith-ctx-claude/scripts/tests/erasing-calls.allowlist`: entries for the
  changed lines that name an eraser.
- `smith-ctx-claude/references/HOOKS.md`: the erase-guard paragraph.
- `docs/smith-ctx-claude/scripts/erase-guard.mjs/`: these documents.

## Order of work

1. Commit these documents.
2. Add the cases and run `sh tests/smith-ctx-claude/scripts/erase-guard.sh`;
   the deny cases fail on the current hook.
3. Change the hook until the test passes.
4. Update the allowlist and `HOOKS.md`; run the erase scan.
5. Run the repository's test runner.
6. Ship with `/smith-ship`.

## Added on 2026-12-08: restore and checkout of a path from HEAD

Files that change, in addition:

- `smith-ctx-claude/scripts/erase-guard.mjs`: two entries in the git discard
  forms.
- Cases for `§restore-discard` to `§redirect-and-move-allowed` in the two
  fixture files named above.
- The erase scan pattern in
  `smith-ctx-claude/scripts/tests/erasing-calls.test.sh`, its planted cases,
  and `erasing-calls.allowlist`.
- `smith-ctx-claude/references/HOOKS.md` ("erase-guard"), which alone lists
  the commands the guard denies and describes the erasing-calls test with
  its allowlist marks.
- `smith-removal/SKILL.md`: its "Enforcement" section is removed, so the
  rule names no file of the harness (see
  `docs/smith-removal/adr/2026-12-10-rule-names-no-harness.md`).

Order: commit the documents; add the cases and see the deny cases fail;
change the hook and the scan; update the allowlist and the two references;
run the test runner; ship.

Proof, in addition: `grep -n 'smith-ctx-claude' smith-removal/SKILL.md` prints nothing; `sh tests/smith-ctx-claude/scripts/erase-guard.sh` and
`sh smith-ctx-claude/scripts/tests/erasing-calls.test.sh` print `PASS`.

## Risks

- A discard form not named stays allowed (a redirect, a cross-device move);
  the decision record names them as accepted limits.
- `git checkout .` and a path after `--` over-deny a command that restores
  a file a person wants restored; the deny reason offers a move instead.
- A new line in `erase-guard.mjs` that names an eraser fails the erase scan
  until it has an allowlist entry.

## Proof

- `sh tests/smith-ctx-claude/scripts/erase-guard.sh`: prints
  `erase-guard: PASS`; before the change the new deny cases fail.
- `sh smith-ctx-claude/scripts/tests/erasing-calls.test.sh`: passes.
- `sh tools/test/run.sh --all`: prints `ALL PASS`.
- `printf '%s' '{"tool_name":"Bash","tool_input":{"command":"git stash drop"}}' | node smith-ctx-claude/scripts/erase-guard.mjs`:
  prints a `deny` decision naming `git stash drop`.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.
