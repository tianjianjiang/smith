# smith-preflight verify-review-receipt test — Spec

> The why is in `intent.md`; the order of work is in `plan.md`. The test is
> `smith-preflight/scripts/tests/verify-review-receipt.test.sh`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §fixture-checked

**EARS**: If a git command that builds the fixture fails, the test shall
stop with a `FAIL:` line and a non-zero status.

**GWT**:
- Given the fixture steps of `verify-review-receipt.test.sh`
- When any of them (`init`, `remote add`, `add`, `commit`, `push`,
  `remote set-head`, `switch`) exits non-zero
- Then the test prints `FAIL:` with the step and exits 1
