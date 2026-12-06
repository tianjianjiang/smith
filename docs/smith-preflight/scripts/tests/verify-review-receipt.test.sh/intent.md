# smith-preflight verify-review-receipt test — Intent

## Problem

`smith-preflight/scripts/tests/verify-review-receipt.test.sh` builds its
fixture repository with git commands whose failure is not checked
(`git init`, `remote add`, `add`, `commit`, `push`, `remote set-head`,
`switch`). A failed step leaves the later cases running against a wrong
fixture and they can pass or fail for the wrong reason.

## Proposed outcome

Every fixture git step stops the test with a `FAIL:` line when it fails.

## Affected users and systems

- Maintainers who run the test.
- `smith-preflight/scripts/verify-review-receipt.sh` is not changed.

## Constraints

- The copy steps already end in `|| fail`; the same form is used.

## Open questions

- None.

## Out of scope

- The earlier `preflight-probe.test.sh` named by the item no longer exists
  at `origin/main`; this test replaced it.
- No ADR: no decision outlives the change.
