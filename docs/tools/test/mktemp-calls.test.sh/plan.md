# Plan: the bare scratch call check, 2026-12-18

## Files that change

`tools/test/mktemp-calls.test.sh`, `tools/test/mktemp-calls.allowlist`,
`tools/test/fixtures/mktemp-calls/planted.tsv` (new).

## Order of work

1. The planted calls and the check, red on them.
2. Convert the calls of the tests, then list the stand-ins.
3. After a rebase, convert the bare calls main added, then re-run the check.

## Risks

- An allowlist line quotes text, so a reworded line turns stale and fails;
  that is the intended signal.
- A new test file that is not a shell script and has no `#!` is not read.

## Proof

- `sh tools/test/mktemp-calls.test.sh` prints `mktemp-calls: PASS (10 allowlisted lines)`.

## Definition of done

What the repository requires of every change: the quality gates of
`smith-dev`, a `smith-preflight` GO, and a converged `smith-review` with its
receipt.
