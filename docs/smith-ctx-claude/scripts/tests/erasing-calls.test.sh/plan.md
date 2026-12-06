# Plan: erase scan gaps and cross-device move-aside

> What is asked for, in `intent.md`; what must hold, in `spec.md`; the
> decisions, in `adr/`.

## Files that change

- `smith-ctx-claude/scripts/tests/erasing-calls.test.sh`: the erasing
  pattern gains `checkout` with a force option or `.`, `tag -d` and
  `update-ref -d`; `ERASING_CALLS_ROOT` and `ERASING_CALLS_ALLOWLIST` may
  name the checkout and the allowlist; new cases for the malformed,
  unreadable and checkout-level exit paths.
- `smith-ctx-claude/scripts/tests/fixtures/erasing-calls/`: new rows in
  `planted.tsv`, new lines in `malformed.allowlist`, a new file `one-call`.
- `smith-ctx-claude/scripts/tests/erasing-calls.allowlist`: the changed
  pattern line and two lines of `smith-git/scripts/tests/branch-name-guard.test.sh`.
- `smith-ctx-claude/scripts/tests/lib/move-aside.mjs` and
  `smith-ctx-claude/scripts/tests/move-aside.test.sh`: the `EXDEV` retry and
  its cases.
- `docs/smith-ctx-claude/scripts/tests/erasing-calls.test.sh/`: these documents.

## Order of work

1. Commit these documents.
2. Add the planted rows and the other cases; run both tests; the new cases
   fail on the current code.
3. Extend the pattern and `moveAside` until both pass.
4. Update the allowlist; run the scan on the checkout.
5. Run the repository's test runner.
6. Ship with `/smith-ship`.

## Risks

- The pattern over-matches a branch switch or a path: the `safe-git-refs`
  row pins the near forms that must stay ignored.
- A nested run of the scan would recurse: the checkout-level cases run only
  when `ERASING_CALLS_ROOT` is unset.
- A fallback folder is left beside a path the helper moved
  (`adr/2026-12-06-move-aside-beside-path.md`).
- The three open questions of `intent.md` stay undecided.

## Proof

- `sh smith-ctx-claude/scripts/tests/erasing-calls.test.sh`: prints
  `erasing-calls: PASS (60 allowlisted lines)`; before the change the new
  planted cases fail.
- `sh smith-ctx-claude/scripts/tests/move-aside.test.sh`: prints
  `move-aside: PASS`; before the change the cross-device cases fail.
- `sh smith-ctx-claude/scripts/tests/run.sh`: the tests that the change
  reaches pass.

## Definition of done

The checks every change of this repository meets, from `smith-dev`,
`smith-preflight` and `smith-review`: the repository's test command passes;
`/smith-preflight` gives GO; the review has converged and its receipt is
recorded; the secret scan finds nothing; commit subjects fit the limit and
carry the attribution trailer; the pull request is merged with a squash and
the worktree is cleaned up.
