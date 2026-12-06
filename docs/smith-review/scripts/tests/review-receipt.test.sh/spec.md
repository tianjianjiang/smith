# smith-review review-receipt test — Spec

> The why is in `intent.md`; the order of work is in `plan.md`. The test is
> `smith-review/scripts/tests/review-receipt.test.sh`; the tool is
> `smith-review/scripts/review-receipt.mjs`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §fail-reason

**EARS**: When the test expects `check` to fail, it shall require the
`review-converged FAIL:` line to start with the named reason.

**GWT**:
- Given a fixture repository with a tampered receipt file and a dirty
  working tree
- When the test expects `receipt incomplete` and the tool prints
  `review-converged FAIL:uncommitted changes the receipt cannot name`
- Then the test fails with a line naming the expected reason

## §fixture-checked

**EARS**: If a git command that builds the fixture fails, the test shall
stop with a `FAIL:` line and a non-zero status.

**GWT**:
- Given the fixture steps of `review-receipt.test.sh`
- When any of them (`init`, `remote add`, `add`, `commit`, `push`,
  `remote set-head`, `switch`, `reset`, `amend`) exits non-zero
- Then the test prints `FAIL:` with the step and exits 1
