# smith-review review-receipt test — Intent

## Problem

`smith-review/scripts/tests/review-receipt.test.sh` has two weaknesses.

- Its `expect_fail` accepts any `review-converged FAIL` line. A case that
  tampers with a receipt (empty file, incomplete receipt, receipt of another
  change) passes when the check fails for another reason, such as a dirty
  working tree.
- The fixture repository is built with git commands that are not checked
  (`git init`, `remote add`, `add`, `commit`, `push`, `remote set-head`,
  `switch`, `reset`, `rebase --amend`). A failed step leaves the later cases
  running against a wrong fixture.

## Proposed outcome

- Every expected failure names the reason the check must give
  (`receipt missing`, `receipt incomplete`, `receipt mismatched`,
  `uncommitted changes`), and the test fails when another reason is given.
- Every fixture git step stops the test with a `FAIL:` line when it fails.

## Affected users and systems

- Maintainers who run `smith-review/scripts/tests/review-receipt.test.sh`.
- `smith-review/scripts/review-receipt.mjs` is not changed.

## Constraints

- The test keeps passing at `origin/main` behaviour of the tool.

## Open questions

- None.

## Out of scope

- The same unchecked fixture setup in
  `smith-preflight/scripts/tests/verify-review-receipt.test.sh` is covered by
  `docs/smith-preflight/scripts/tests/verify-review-receipt.test.sh/`.
- `smith-review/scripts/tests/preflight-probe.test.sh` no longer exists at
  `origin/main`; its role moved to the test above.
- No ADR: no decision outlives the change.
