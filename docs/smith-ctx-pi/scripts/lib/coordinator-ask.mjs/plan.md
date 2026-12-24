# Plan: a pi guard's question goes to the coordinator of an Orca worker

> What is asked for, in `intent.md`; what must hold, in `spec.md`; the
> decision, in `adr/`.

## Files that change

- `smith-ctx-pi/scripts/lib/coordinator-ask.mjs` (new): the worker probe,
  the question, the answer.
- `smith-ctx-pi/scripts/lib/guard.mjs`: the ask branch.
- `smith-ctx-pi/scripts/external-write-guard.mjs`: its own ask path.
- `tools/test/helpers/pi-extension.sh`: the fake pi does not pass on the
  caller's Orca terminal handle, so existing tests never reach a real
  coordinator.
- `tests/smith-ctx-pi/scripts/lib/coordinator-ask.sh` (new), and
  `tests/smith-ctx-pi/scripts/external-write-guard.sh`.
- `smith-ctx-pi/references/EXTENSIONS.md`: how it works and how a
  coordinator answers.
- `docs/smith-ctx-pi/scripts/lib/coordinator-ask.mjs/` (these documents and
  the ADR), and a section in the documents of `guard.mjs` and
  `external-write-guard.mjs`.

For the fence (`adr/2026-12-23-fenced-payload.md`): `coordinator-ask.mjs`,
its test, `EXTENSIONS.md` and these documents, test first.

## Order of work

1. Commit these documents.
2. Write the test with a fake `orca`; run it; it fails.
3. Write `coordinator-ask.mjs`, then change the frame and the guard until it
   passes.
4. Update `EXTENSIONS.md`.
5. Run the repository's test runner.

## Risks

- The `worker-list` output is read by field name (`terminal`, `liveness`,
  `outcome`, `terminalState`, `nextCursor`); a change of the Orca command line
  makes a worker look like a non-worker and brings back the dialog. The
  error code of a timeout is not documented; the guard also keeps its own
  timer, so the call is blocked either way.
- A coordinator that never answers holds the call for 30 minutes, then the
  call is blocked.

## Proof

- `sh tests/smith-ctx-pi/scripts/lib/coordinator-ask.sh` prints `PASS`;
  before the change it fails.
- `sh tests/smith-ctx-pi/scripts/external-write-guard.sh` and the tests of
  the other guards still print `PASS`.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.
