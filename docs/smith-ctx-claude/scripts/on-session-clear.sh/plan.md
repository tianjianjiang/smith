# Plan: the flag-removal hint of the session-clear hook

> What is asked for, in `intent.md`; what must hold, in `spec.md`; the
> decision, in `adr/2026-12-06-trash-hint-fallback.md`.

## Files that change

- `smith-ctx-claude/scripts/on-session-clear.sh`: the hint, in the notes
  block after the "same repository, selectable" rows, and the comment at
  the flag-key allowlist that names the command.
- `smith-ctx-claude/scripts/test-inject-plan.sh`: Test 70 pins the probe
  to a present program; new Tests 70b and 70c; the `TOTAL` count.
- `docs/smith-ctx-claude/scripts/on-session-clear.sh/`: these documents.

## Order of work

1. Commit these documents.
2. Add Tests 70b and 70c and run them; both fail on the current hook.
3. Change the hook until Tests 70, 70b and 70c pass.
4. Run the whole test file and the repository's test runner.
5. Ship with `/smith-ship`.

## Risks

- The hint grows a branch; a later edit of one wording can leave the other
  two stale. Each form has its own test.
- `SMITH_TRASH_PROBE` is read by the hook in production. Unset, it has no
  effect.

## Proof

- `bash smith-ctx-claude/scripts/test-inject-plan.sh`: Tests 70, 70b and
  70c pass; before the change 70b and 70c fail.
- `sh smith-ctx-claude/scripts/tests/run.sh --all`: prints `ALL PASS`.
- `grep -n 'usr/bin/trash' smith-ctx-claude/scripts/on-session-clear.sh`:
  the command is built only inside the branch that probes the program.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.
