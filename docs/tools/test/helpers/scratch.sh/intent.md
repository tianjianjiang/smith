# Intent: one way for a test to make a scratch folder or file

Status: proposed on 2026-12-18.

## Problem

Tests make scratch folders and files. On macOS the call without a name
template ignores the setting that moves temporary files, so a test that makes
its folder that way escapes the folder its run made for itself, and the run
leaves entries in the user's temporary folder. Each test wrote its own call,
and no two agreed.

## Proposed outcome

A test makes a scratch folder or file in one way that always lands in the
folder the run set for temporary files, on macOS and on Linux.

## Affected users and systems

Everyone who writes or runs a test; every test that makes a scratch folder or
file.

## Constraints

- A test that cannot source the helper writes the same template out.
- The helper makes only an empty folder or file, and removes nothing.

## Open questions

None.

## Out of scope

Removing what a run made, which `docs/tools/test/plan.md` "2026-12-18" places
in the runner.
