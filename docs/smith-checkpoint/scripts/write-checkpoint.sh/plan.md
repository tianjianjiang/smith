# Plan: write-checkpoint.sh messages about moved files

Implements `spec.md`. Where this plan and `spec.md` disagree, `spec.md` wins
and this file is corrected in the same commit.

## Files that change

- `smith-checkpoint/scripts/write-checkpoint.sh`: the stderr line, the error
  line of a failed comparison, `relocation_summary`, the backup warning, and the
  new error when the move of an identical copy fails.
- `smith-checkpoint/scripts/tests/write-checkpoint.test.sh`: T6 asserts the new
  wording; a new T6 case fails `mktemp -d`.
- `smith-checkpoint/references/checkpoint-state-integrity/spec.md` and
  `plan.md`: the Reload block string they quote.
- This folder.

## Order of work

1. Documents, one commit.
2. The failing assertions (wording, then the no-temp-folder case), then the
   change; the test passes.

## Risks

- Anything that parses the Reload block line `moved «n», removed «n», renamed
  «n»` would stop matching. `git grep` finds only the test and the two
  reference documents above.
- The backup warning branch has no test; the wording change is one literal.

## Proof

- `sh smith-checkpoint/scripts/tests/write-checkpoint.test.sh` fails at
  `T6: reload block must report the relocation counts` before the change and
  exits 0 after it.
- `sh smith-checkpoint/scripts/tests/run-all.sh` prints `ALL PASS`.

## Definition of done

What `smith-dev` "Pre-PR Quality Gates" and "Before You Finish", `smith-preflight`
and `smith-review` already require of every change: the tests pass, the
secret scan is clean, `/smith-review` has converged, and `/smith-preflight`
reports `GO`.
