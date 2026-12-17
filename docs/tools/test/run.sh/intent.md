# tools/test/run.sh full-run record — Intent

## Problem

`/smith-preflight` is to check that the full tests were run on the machine
of the person who ships (`docs/smith-preflight/scripts/verify-test-run.sh/`).
It can only read evidence, and the runner leaves none: after a run, nothing
says whether it was the full suite, whether it passed, for which tree, or on
which system.

## Proposed outcome

After every `sh tools/test/run.sh --all`, whatever its result, the runner
writes one small record for the checkout: the tested tree, the result, the
skipped tests, the platform and the start and end time. No other mode writes
it. The record sits where no commit can carry it.

## Affected users and systems

- Anyone who runs the full suite: one file appears in the git directory of
  the checkout.
- The `tests-run-locally` probe of `smith-preflight`, which reads it.
- `tools/test/run-affected.sh`, which runs `run.sh --all` as its fallback;
  that run is a full run and writes the record.

## Constraints

- The record is outside the working tree and outside any tracked file, per
  checkout (a linked worktree has its own).
- It states what happened; it holds no rule about which tests are needed.
- No global configuration and no file in a home folder.
- A run on CI records nothing a developer machine can inherit: the record
  never leaves the checkout that ran.

## Open questions

- None.

## Out of scope

- Reading or judging the record (the probe does that).
- A record for `--list`, `--jobs`, an explicit list or the changed-tests run.
