# Plan: the failure branches of mark-session-restart.sh

Implements `spec.md`. Where this plan and `spec.md` disagree, `spec.md` wins
and this file is corrected in the same commit.

## Files that change

- `smith-ctx-claude/scripts/tests/mark-session-restart.test.sh` (new).
- This folder.

## Order of work

1. Documents, one commit.
2. The test, which passes at once: it pins what the script does.
3. Mutation check: with the temp-file move of the marker branch removed from
   the script, the test fails.

## Risks

- The stand-in `mv` matches on the destination name; a script that renames in
  another way is no longer covered, and the control case would still pass.

## Proof

- `bash smith-ctx-claude/scripts/tests/mark-session-restart.test.sh` prints
  `PASS: mark-session-restart`.
- With the line `[[ -e "$TMP" ]] && mv -- "$TMP" …` of the marker branch
  replaced by `:`, the test fails at `the temp file must be moved out of the plans folder`.

## Definition of done

What `smith-dev` "Pre-PR Quality Gates" and "Before You Finish", `smith-preflight`
and `smith-review` already require of every change: the tests pass, the
secret scan is clean, `/smith-review` has converged, and `/smith-preflight`
reports `GO`.
