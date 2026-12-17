# Plan: the verify-anchors action (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-axiom-identifier/action.yml`: a composite action with the input `root`
  (default `.`) and one step that runs
  `"$GITHUB_ACTION_PATH/scripts/verify-anchors.sh"` with `sh`. The input goes
  through an environment variable, not into the script text, and a value that
  begins with `-` is refused with exit status 2 before the script runs.
- `tools/test/helpers/anchor-fixture.sh`: makes a valid or a stale fixture
  repository.
- `tests/tools/test/helpers/anchor-fixture.sh`: its test, written first.
- `.github/workflows/ci.yml`: a job `action` that builds the fixtures, runs the
  action on each by `uses: $/smith-axiom-identifier`, with `root: --signatures`
  (expected to fail), and on the repository itself with no input.
- `docs/.github/workflows/ci.yml/`: a spec for the `action` job, and `adr/`
  with the decisions on required checks and immutable releases.
- `docs/smith-axiom-identifier/action.yml/`: these documents and `adr/` with
  the decisions on the path, the input and the release rule (exact tags,
  manual signed tags, Semantic Versioning and the first tag).

## Order of work

1. `docs(smith-axiom-identifier): intent, spec, plan and ADRs for the action`.
2. `feat(smith-axiom-identifier): add the verify-anchors composite action`: the
   test of the helper first (red), the helper, `action.yml`, the CI job.

## Risks

- `$/` is GitHub's recommended form for an action in the workflow's own
  repository (workflow-syntax, "Using an action in the same repository as the
  workflow at the running commit"). Whether the runner accepts it under the
  repository's SHA-pinning policy is shown only by a CI run. If the run rejects
  it, the job falls back to `./smith-axiom-identifier` and this plan, the spec
  and the job's documents say so in the same commit.
- `gh actions-lock` does not follow a `./` action and reports a notice. It
  reports nothing for `$/`. Either way the lockfile stays as it is, because the
  action uses no other action.
- A missing `git` is reported by the script as "not inside a git checkout"
  with exit status 2, the same as a folder that is no checkout. The action
  inherits this.

## Proof

- The test of the helper fails before the helper exists and passes after:

  ```shell
  sh tests/tools/test/helpers/anchor-fixture.sh
  ```

  expected last line: `anchor-fixture: all tests pass`, exit 0.
- `sh tools/test/run.sh --all` ends with every test passing.
- `gh actions-lock --no-fix` prints `All 1 workflow valid` and
  `git diff --exit-code .github/workflows/actions.lock` exits 0.
- On the pull request, the job `action` succeeds: its step "The action passes a
  valid anchor" succeeds, "The action fails a stale anchor" has the outcome
  `failure` and "Require that the stale anchor failed the action" is skipped.
- The run line of the action, run by hand with `GITHUB_ACTION_PATH` set, exits
  0 on the valid fixture, 1 on the stale one, and 2 for the values
  `--signatures` and `--help`.
- `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0, which is
  also what the step "The action checks this repository by default" shows.

## Definition of done

Everything the repository requires of every change: `smith-dev` quality
gates, `smith-preflight` GO, and the `smith-review` receipt.
