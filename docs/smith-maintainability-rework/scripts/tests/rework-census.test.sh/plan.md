# Plan: rework-census test failure line (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-maintainability-rework/scripts/tests/rework-census.test.sh`: `run()`
  writes its `FAIL:` line to standard error; one new check of that.
- `docs/smith-maintainability-rework/scripts/tests/rework-census.test.sh/`: these documents.

## Order of work

1. `docs(smith-maintainability-rework): add intent, spec and plan`.
2. `test(smith-maintainability-rework): show census failure line`: the check
   first, seen failing, then the one-line fix.

## Risks

- Mechanism: every call of `run()` is a command substitution, so its standard
  output is captured, and its `exit 1` ends only the substitution. Writing the
  line to standard error shows it without changing the captured output.
- A stderr line is not counted in `failures`; the later `expect` on the
  empty result still fails, so the run still exits non-zero.

## Proof

- `sh smith-maintainability-rework/scripts/tests/rework-census.test.sh`
  ends with its usual pass line and exit 0.
- Before the fix, the new check prints a `FAIL:` line and exits non-zero.

## Definition of done

Everything the repository requires of every change: `smith-dev` quality
gates, `smith-preflight` GO, and the `smith-review` receipt.
