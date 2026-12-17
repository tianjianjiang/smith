# smith-preflight local-test-run probe — Intent

## Problem

The tests of this repository must be run in full on the machine of the
person who ships, because CI covers Linux only and the quality of the tests
is not yet enough to rely on a partial run. Nothing checks it. A change can
be pushed after a run of the selected tests, after a failed full run, or
after a full run of an older tree.

`/smith-preflight` already reads evidence for other claims (the review
receipt, the spawn ledger) and runs nothing itself.

## Proposed outcome

`/smith-preflight` gains one machine check, `tests-run-locally`, that reads
the record which `sh tools/test/run.sh --all` writes (its format is in
`docs/tools/test/run.sh/spec.md`) and prints one verdict line: `PASS` when
the last full run on this machine passed for the tree being shipped, and
`FAIL` with the reason otherwise. Preflight runs no test.

## Affected users and systems

- Anyone who runs `/smith-preflight` in this repository: one more verdict.
- `smith-preflight/SKILL.md`: a live-state line, a check entry, a check
  paragraph and a tool grant.
- `tools/test/run.sh` writes the record (documented under
  `docs/tools/test/run.sh/`).

## Constraints

- The check reads evidence; it holds no rule about which tests a change
  needs, and shares no code with `smith-review`.
- It names no harness and is found like its sibling probes.
- A record from CI, another platform or another tree never counts.

## Open questions

- None.

## Out of scope

- Routing in `/smith-ship`.
- Judging skipped tests: the record lists them; the probe does not.
- Making a full run faster.
