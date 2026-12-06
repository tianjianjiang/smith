# Plan: hung removal is gone after the runner exits (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-skills/scripts/tests/behaviour-eval.test.sh`: a check after the
  runner is waited for in `cleanup-step-hangs`.
- `docs/smith-skills/scripts/tests/behaviour-eval.test.sh/`: these documents.
  No ADR: the change takes no decision that outlives it.

## Order of work

1. `docs(smith-skills): add intent, spec and plan for hung removal test`.
2. `test(smith-skills): check hung removal stops with the runner`.

## Risks

- The runner may stop the removal a moment after it exits; the check waits a
  bounded time (50 tenths of a second, as the other wait of the case) before it
  fails.
- `kill -0` also succeeds on a zombie where nothing reaps it, and a reused
  process id within that time is very unlikely; both are accepted.

## Proof

Run in the repository root.

1. Stand-in: in an OS temporary copy of the test, make the fake removal
   ignore SIGTERM and the runner copy not signal it; run the copy. Expected:
   `FAIL: cleanup-step-hangs: the hanging removal outlived the runner`, and
   `kill -0` on the recorded id fails afterwards.
2. `sh smith-skills/scripts/tests/behaviour-eval.test.sh`. Expected: success.
3. `sh smith-skills/scripts/tests/run-all.sh`. Expected: success.

## Definition of done

What the repository requires of every change: `smith-dev` quality gates,
`smith-preflight` GO, and a converged `smith-review` with its receipt.
