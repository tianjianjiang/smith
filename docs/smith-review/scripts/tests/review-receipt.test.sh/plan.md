# Plan: strict failures in the review-receipt test (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-review/scripts/tests/review-receipt.test.sh`: `expect_fail` takes a
  reason; fixture git steps end in `|| fail`.
- `docs/smith-review/scripts/tests/review-receipt.test.sh/`: these documents.

## Order of work

1. `docs(smith-review): add intent, spec and plan for the receipt test`.
2. `test(smith-review): name the reason of each expected receipt failure`.

## Risks

- A reason string that the tool later rewords fails the test; the strings
  are the stable prefixes of `smith-review/scripts/review-receipt.mjs` and
  `smith-review/scripts/lib/review-receipt.mjs`.

## Proof

- `sh smith-review/scripts/tests/review-receipt.test.sh` prints
  `PASS: review-receipt`.
- With a copy of the test that dirties the tree before the tampered-receipt
  cases, it prints `FAIL: expected a FAIL line for 'receipt missing', got:
  review-converged FAIL:uncommitted changes ...` and exits 1.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
