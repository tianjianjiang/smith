# Intent: a bare scratch call in a test fails a check

Status: proposed on 2026-12-18.

## Problem

A test or a test tool that makes a scratch folder or file without a name
template escapes the run's own folder on macOS. One such call added after the
others were converted brings the stray entries back, and nothing says so.

## Proposed outcome

A call without a name template in a test or in test tooling fails a check that
names the file and line, until the call uses the helper or is listed with its
reason.

## Affected users and systems

Everyone who adds or changes a test; the test runner, which runs the check
with the other tests.

## Constraints

- A stand-in that runs the real `mktemp` for the script under test, and text
  the tests expect verbatim, are listed with a reason; nothing else is.
- The check reads files; it erases none and writes only in its own scratch folder.

## Open questions

None.

## Out of scope

Calls outside tests and test tooling; the scripts the tests start make their
entries under `TMPDIR` by their own change.
