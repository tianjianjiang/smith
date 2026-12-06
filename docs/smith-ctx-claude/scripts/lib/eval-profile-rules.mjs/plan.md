# Plan: the installed-copy check of the live evals

Implements `spec.md`. Where this plan and `spec.md` disagree, `spec.md` wins
and this file is corrected in the same commit.

## Files that change

- `smith-ctx-claude/scripts/lib/eval-profile-rules.mjs`: the test for a change
  of `CLAUDE_CONFIG_DIR` skips the arguments of `echo` and `printf` unless they run a command.
- `smith-ctx-claude/scripts/tests/eval-profile-rules.test.sh`: cases for the
  first four requirements.
- `smith-ctx-claude/scripts/tests/auto-context-reset.live-eval.mjs`: the
  `catch` in `removeMemoryFile` ignores only `ENOTEMPTY`.
- This folder, with `adr/`.

## Order of work

1. Documents (this folder), one commit.
2. Failing cases in `eval-profile-rules.test.sh`.
3. The change to `eval-profile-rules.mjs`; the cases pass.
4. The `catch` in `auto-context-reset.live-eval.mjs`.

## Risks

- A user function named `echo` that runs its arguments is read as printing; a
  name printed after a quoted `;` is read as a change (see the ADR).
- The fourth requirement has no offline test: the live eval needs a login. The
  catch clause is shown by `node --check` and by the inline call under Proof.

## Proof

- `sh smith-ctx-claude/scripts/tests/run.sh smith-ctx-claude/scripts/tests/eval-profile-rules.test.sh`
  exits 0; before the change it fails at the printed-name case.
- `node --check smith-ctx-claude/scripts/tests/auto-context-reset.live-eval.mjs`
  exits 0.
- `node -e` on a non-empty folder with the same `try`/`catch` shape ignores
  `ENOTEMPTY` and throws `ENOTDIR` for a file path.
- `sh smith-ctx-claude/scripts/tests/run.sh --all` prints `ALL PASS`.

## Definition of done

What `smith-dev` "Pre-PR Quality Gates" and "Before You Finish", `smith-preflight`
and `smith-review` already require of every change: the tests pass, the
secret scan is clean, `/smith-review` has converged, and `/smith-preflight`
reports `GO`.
