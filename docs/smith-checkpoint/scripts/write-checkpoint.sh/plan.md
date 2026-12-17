# Plan: write-checkpoint.sh messages about moved files

Implements `spec.md`. Where this plan and `spec.md` disagree, `spec.md` wins
and this file is corrected in the same commit.

## Files that change

- `smith-checkpoint/scripts/write-checkpoint.sh`: the stderr line, the error
  line of a failed comparison, `relocation_summary`, the backup warning, and the
  new error when the move of an identical copy fails.
- `tests/smith-checkpoint/scripts/write-checkpoint.sh`: T6 asserts the new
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

- `sh tests/smith-checkpoint/scripts/write-checkpoint.sh` fails at
  `T6: reload block must report the relocation counts` before the change and
  exits 0 after it.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

## Definition of done

What `smith-dev` "Pre-PR Quality Gates" and "Before You Finish", `smith-preflight`
and `smith-review` already require of every change: the tests pass, the
secret scan is clean, `/smith-review` has converged, and `/smith-preflight`
reports `GO`.

## 2026-12-17: retry with `at=`

Implements the section of the same date in `spec.md`.

### Files that change

- `smith-checkpoint/scripts/write-checkpoint.sh`: the `at=` argument and its
  check, the skip of a backend that holds the heading, no rollback of a
  skipped Serena, the start line and the rerun hint.
- `smith-checkpoint/SKILL.md`: the argument list and the sentence about a
  partially completed retry.
- `tests/smith-checkpoint/scripts/write-checkpoint.sh`: cases R1 to R10.
- `docs/smith-checkpoint/adr/2026-12-17-retry-heading-identity.md`.

### Order of work

1. Documents, one commit.
2. The failing cases R1 to R10, then the change; the suite passes.

### Risks

- A backend skipped on a heading match keeps older text if the retry's body
  differs; accepted, see the intent.
- `audit-checkpoint.sh` reads only the body file and never the heading, so it
  is unaffected.

### Proof

- `sh tests/smith-checkpoint/scripts/write-checkpoint.sh` fails at R1 before
  the change and exits 0 after it.
- `bash smith-checkpoint/scripts/audit-checkpoint.sh` on a body still passes.
- `grep -n 'at=' smith-checkpoint/SKILL.md` shows the argument and the
  sentence.

### Definition of done

What `smith-dev`, `smith-preflight` and `smith-review` already require of
every change: tests pass, secret scan clean, `/smith-review` converged,
`/smith-preflight` reports `GO`.
