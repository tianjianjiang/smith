# Plan: smith-axiom-identifier scripts

Source: `intent.md` (section 2026-12-10) and `spec.md` in this folder.

## Files that change

- `smith-axiom-identifier/scripts/verify-anchors.sh`
- `tests/smith-axiom-identifier/scripts/verify-anchors.sh`
- `smith-ctx-claude/scripts/tests/erasing-calls.allowlist`
- this folder

## Order of work

1. Documents and the test of NE-1 in one commit with the change; the test was
   run first against the old script and failed on the recorded erasing call.
2. Remove the exit trap and the three allowlist lines; the tool lists of the
   test drop the erasing program they linked in; the test case that required
   the check to remove its scratch folder now requires that the folder is made
   in `TMPDIR` and left there.

## Risks

- A scratch folder remains in the temporary area after each run; the
  operating system purges it.

## Proof

- `sh tests/smith-axiom-identifier/scripts/verify-anchors.sh`: the last line
  reads `verify-anchors: all tests pass`; before the change it printed
  `FAIL: the check erased: -rf …`.
- `sh smith-ctx-claude/scripts/tests/erasing-calls.test.sh`: prints
  `erasing-calls: PASS`.

## Definition of done

What the repository requires of every change: the quality gates of
`smith-dev`, a `smith-preflight` GO, and a converged `smith-review` with its
receipt.
