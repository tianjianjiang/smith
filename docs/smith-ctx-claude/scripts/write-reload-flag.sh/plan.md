# Plan: the failure branch of write-reload-flag.sh

Implements `spec.md`. Where this plan and `spec.md` disagree, `spec.md` wins
and this file is corrected in the same commit.

## Files that change

- `smith-ctx-claude/scripts/tests/write-reload-flag.test.sh` (new).
- This folder.

## Order of work

1. Documents, one commit.
2. The test, which passes at once: it pins what the script does.
3. Mutation check: with the temp-file move of the failure branch removed from
   the script, the test fails.

## Risks

- The stand-in `mv` matches on the destination name; a script that renames in
  another way would no longer be covered, and the control case would still pass.

## Proof

- `bash smith-ctx-claude/scripts/tests/write-reload-flag.test.sh` prints
  `PASS: write-reload-flag`.
- With the line `[[ -e "$TMP" ]] && mv -- "$TMP" …` of the script replaced by
  `:`, the test fails at `the temp file must be moved out of the plans folder`.

## Definition of done

What `smith-dev` "Pre-PR Quality Gates" and "Before You Finish", `smith-preflight`
and `smith-review` already require of every change: the tests pass, the
secret scan is clean, `/smith-review` has converged, and `/smith-preflight`
reports `GO`.
