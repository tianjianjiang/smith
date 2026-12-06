# Plan: erase-guard discard forms

> What is asked for, in `intent.md`; what must hold, in `spec.md`; the
> decisions, in `adr/`.

## Files that change

- `smith-ctx-claude/scripts/erase-guard.mjs`: `truncate` joins the erasing
  programs; a table of git discard forms next to `GIT_ERASING_FLAGS`; the
  deep-wrap word list.
- `smith-ctx-claude/scripts/tests/fixtures/erase-guard/commands.tsv` and
  `deeply-wrapped.tsv`: the cases of `spec.md`.
- `smith-ctx-claude/scripts/tests/erasing-calls.allowlist`: entries for the
  changed lines that name an eraser.
- `smith-ctx-claude/references/HOOKS.md`: the erase-guard paragraph.
- `docs/smith-ctx-claude/scripts/erase-guard.mjs/`: these documents.

## Order of work

1. Commit these documents.
2. Add the cases and run `sh smith-ctx-claude/scripts/tests/erase-guard.test.sh`;
   the deny cases fail on the current hook.
3. Change the hook until the test passes.
4. Update the allowlist and `HOOKS.md`; run the erase scan.
5. Run the repository's test runner.
6. Ship with `/smith-ship`.

## Risks

- A discard form not named stays allowed (`git restore`, a redirect, a
  cross-device move); `intent.md` lists them as open questions.
- `git checkout .` and a path after `--` over-deny a command that restores
  a file a person wants restored; the deny reason offers a move instead.
- A new line in `erase-guard.mjs` that names an eraser fails the erase scan
  until it has an allowlist entry.

## Proof

- `sh smith-ctx-claude/scripts/tests/erase-guard.test.sh`: prints
  `erase-guard: PASS`; before the change the new deny cases fail.
- `sh smith-ctx-claude/scripts/tests/erasing-calls.test.sh`: passes.
- `sh smith-ctx-claude/scripts/tests/run.sh --all`: prints `ALL PASS`.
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
