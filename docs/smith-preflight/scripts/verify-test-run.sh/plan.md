# Plan: local-test-run probe (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit. The writer's plan is
> `docs/tools/test/run.sh/plan.md`; both ship in one pull request.

## Files that change

- `smith-preflight/scripts/verify-test-run.sh`: new, the probe.
- `smith-preflight/SKILL.md`: live-state line, check entry, check paragraph,
  `allowed-tools` grant.
- `tests/smith-preflight/scripts/verify-test-run.sh`: new test.
- `evals/smith-preflight/SKILL.md/`: one behaviour case and its `eval.yaml`.
- `smith-ship/SKILL.md`: step 0 expects a `tests-run-locally FAIL` before
  step 4, and step 4 runs the full local test run (a `/smith-ship` starts
  before its commit, so the new check fails there on every change).
  `evals/smith-ship/SKILL.md/` holds its two behaviour cases;
  `docs/smith-ship/spec.md` its requirement.
- `docs/smith-preflight/scripts/verify-test-run.sh/`: these documents.

## Order of work

1. Documents (this folder and `docs/tools/test/run.sh/`), one commit.
2. Failing tests: the writer's (`tests/tools/test/run.sh`) and the probe's.
3. The writer in `tools/test/run.sh`.
4. The probe script, then the `SKILL.md` change with its behaviour case.

## Risks

- A test that writes into the working tree during a full run changes the
  tree, so the run records `FAIL` (`tree-changed`): a real finding.
- The probe's skills path differs per profile: the line has the form of its
  siblings and the test runs it in both configuration forms.

## Proof

- `sh tests/smith-preflight/scripts/verify-test-run.sh` prints
  `PASS: verify-test-run`; before the script exists it prints `FAIL:`.
- `sh tests/tools/test/run.sh` prints `PASS`; `sh tools/test/run.sh --list`
  lists both new tests.
- `sh tools/test/run.sh --all` on this branch, then
  `sh smith-preflight/scripts/verify-test-run.sh` prints
  `tests-run-locally PASS` once the change is committed.
- The behaviour cases (`evals/smith-ship/SKILL.md/`) parse likewise and are
  not run.
- The behaviour case parses (`evals/smith-preflight/SKILL.md/cases/` and
  `eval.yaml`, checked as YAML). It is written and not run: running needs
  an API key the repository does not hold.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
