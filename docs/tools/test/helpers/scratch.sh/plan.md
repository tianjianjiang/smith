# Plan: the scratch helper, 2026-12-18

## Files that change

`tools/test/helpers/scratch.sh` and `tests/tools/test/helpers/scratch.sh`
(new); every test that made a scratch entry without a template, named in
`docs/tools/test/plan.md` "2026-12-18".

## Order of work

1. The test of the helper, red.
2. The helper.
3. Each test that made a bare call switches to it.

## Risks

A test that runs in a copy of the repository that lacks `tools/test/helpers/`
cannot source the helper; it writes the template out, and
`tools/test/mktemp-calls.test.sh` allows that form.

## Proof

- `sh tests/tools/test/helpers/scratch.sh` prints `PASS: scratch`.

## Definition of done

What the repository requires of every change: the quality gates of
`smith-dev`, a `smith-preflight` GO, and a converged `smith-review` with its
receipt.
