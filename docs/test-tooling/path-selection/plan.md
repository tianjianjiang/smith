# Plan: gaps left by the move, 2026-12-07

Intent: `docs/test-tooling/path-selection/intent.md` "Gaps left by the move".
Contract: `docs/test-tooling/path-selection/spec.md` "Requirements added
2026-12-07". This file plans only that change. The plan for path selection
itself, which `spec.md` defers to this file, is not written: it waits for
the owner's ruling that path selection becomes the default.

## Files that change

- `tools/test/run.sh`: resolve the base, add `--jobs`.
- `tools/test/select.mjs`: add the checker to `RUNNER_FILES`.
- `tools/test/verify-self-containedness.sh`: take the job count from
  `run.sh --jobs`.
- `tests/tools/test/run.sh`, `tests/tools/test/run-affected.sh`: one
  case per requirement.
- `docs/test-tooling/path-selection/` (with
  `adr/2026-12-07-one-job-count.md`) and
  `docs/test-tooling/layout/plan.md`.

## Order of work

1. Documents, in one commit.
2. Tests of the three requirements, run to see each fail.
3. The three changes, each until its test passes.
4. The full run of `tools/test/run.sh --all`.

## Risks

- The fake repositories of `tests/tools/test/` copy the tools by name, so a
  tool that began to source another file would break them. The job count
  therefore comes from `run.sh --jobs`, a file every fake already holds.
- A repository without `origin/HEAD`, as the fake ones, must keep the
  previous behaviour: the fallback is `origin/main`.

## Proof

- `sh tests/tools/test/run.sh` ends with `PASS: run`.
- `sh tests/tools/test/run-affected.sh` ends with `PASS: run-affected`.
- `sh tools/test/run.sh --all` ends with every test passing, except the
  failures that `origin/main` already has.
- `SMITH_TEST_JOBS=0 sh tools/test/verify-self-containedness.sh` fails with
  `SMITH_TEST_JOBS must be a positive whole number`.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
