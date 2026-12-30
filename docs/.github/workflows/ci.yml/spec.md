# Spec: the action job of ci.yml

Authoritative code: the job `action` of `.github/workflows/ci.yml`. What the
action itself shall do is in
`docs/smith-axiom-identifier/action.yml/spec.md`.

## §action-job-runs-the-action

While CI runs for a pull request or a push to `main`, the job `action` shall
run the action `smith-axiom-identifier` of the commit under test on a valid
fixture, on a stale fixture, with `root: --signatures` and on this repository,
and shall fail the job when the valid fixture or this repository fails, or
when the stale fixture or the option passes.

- Given the job `action` on a commit whose action passes a valid anchor, fails a
  stale one and refuses `root: --signatures`, and whose job `anchors` succeeds
- When CI runs
- Then the job succeeds, and its step "The action fails a stale anchor" has the
  outcome `failure`.

## §action-job-catches-a-passing-stale-fixture

If the action passes the stale fixture, the job `action` shall fail.

- Given a commit whose action succeeds on a stale fixture
- When CI runs
- Then the step "Require that the stale anchor failed the action" fails and so
  does the job.

## §action-job-catches-a-passing-option

If the action passes `root: --signatures`, the job `action` shall fail.

- Given a commit whose action succeeds with `root: --signatures`
- When CI runs
- Then the step "Require that the option failed the action" fails and so does
  the job.

## 2026-12-22: the lockfile check

Authoritative code: the first steps of the job `check` of
`.github/workflows/ci.yml`, `.github/workflows/actions.lock`, and the
extension `github/gh-actions-lock` (its `verify` action and `--verify` mode).
The test is `tests/.github/workflows/ci.yml.sh`.

## §lock-check-runs

While CI runs for a pull request or a push to `main`, the job `check` shall run
the lockfile check, with no condition on the job or on the step.

- Given `ci.yml` with the job `check` and the triggers `pull_request` and push
  to `main`
- When the test reads the job
- Then the job holds exactly one step that runs `github/gh-actions-lock` at a
  `verify/vX.Y.Z` tag and that step has no `if:`.

## §lock-check-is-frozen

The lockfile check shall run in the extension's frozen mode, `--verify`, which
reads the lockfile and the action repositories and writes nothing.

- Given the lockfile check step
- When the test reads its keys
- Then it has no `args:` key, so the action's default `--verify` applies.

## §lock-check-is-read-only

The workflow shall grant no write permission, and the lockfile check shall run
with the token CI already has.

- Given `ci.yml`
- When the test reads its permissions
- Then `contents: read` is granted at the top and no `: write` permission
  appears anywhere.

## §lock-check-is-locked

The action that runs the check shall be recorded in `actions.lock`, as a
workflow entry of `ci.yml` and as a dependency with a full commit hash.

- Given `ci.yml` and `actions.lock`
- When the test looks up the action's `uses:` value
- Then the lockfile lists it under `.github/workflows/ci.yml` and holds a
  dependency entry with a `sha1-` commit, and `gh actions-lock --no-fix` reports
  every workflow valid.

## §lock-check-fails-out-of-sync

If a `uses:` of a workflow has no lockfile entry, an entry does not match its
`uses:`, or a locked commit no longer verifies upstream, the lockfile check
shall fail the job.

- Given a workflow that uses `github/gh-actions-lock@verify/v0.5.1` and a
  lockfile without that entry
- When `gh actions-lock --verify` runs, the mode the step runs
- Then it exits 1 and names the action as "Not pinned" (shown under Proof in
  `plan.md`).

## §dependabot-pull-request-passes

When Dependabot opens a pull request that changes a `uses:` of `ci.yml`, the
pull request shall also change `actions.lock`, so that the lockfile check
passes. If it does not, the check fails the pull request and a maintainer runs
`gh actions-lock` on the branch.

- Given a Dependabot pull request that bumps an action of `ci.yml`
- When the job `check` runs on it
- Then `actions.lock` is among the changed files and the step succeeds (observed
  on the first such pull request after the merge; `plan.md` Proof 3).

## 2026-12-24: pi for the loader checks

Authoritative code: the steps "Install pi for the loader checks" and "Require
pi for the loader checks" of the job `check`, `.github/pi/` and `tools/test/helpers/pi-loader.sh`
([2026-12-24-pi-install](adr/2026-12-24-pi-install.md)). The tests are
`tests/.github/workflows/ci.yml.sh` and `tests/tools/test/helpers/pi-loader.sh`.

## §pi-installed

Before the job `check` runs the tests, it shall install the pi of
`.github/pi/package-lock.json` with `npm ci --ignore-scripts` and put it on
`PATH`. A later step shall fail the job when no `pi` is on `PATH`. Neither
step shall have an `if:` or a `continue-on-error:`.

- Given `ci.yml`
- When the test reads the job `check`
- Then the install step runs in `.github/pi` and adds its `node_modules/.bin`
  to `GITHUB_PATH`, the step that runs `command -v pi` follows it, and
  `sh tools/test/run.sh --all` follows both. Neither pi step has an `if:` or a
  `continue-on-error:`.

## §plain-npm-layout

Where the `pi` on `PATH` is the launcher of a plain npm install,
`tools/test/helpers/pi-loader.sh` shall load extensions with the package that
the launcher links into.

- Given a `node_modules/.bin/pi` that links into the package
- When `pi_find_package` runs
- Then it prints the `dist/index.js` of that package.

## 2026-12-24: the job anchors

Authoritative code: the jobs `anchors` and `action` of `ci.yml`
([2026-12-24-anchor-job](adr/2026-12-24-anchor-job.md)). The test is
`tests/.github/workflows/ci.yml.sh`.

## §anchors-apart-from-pi

While CI runs for a pull request or a push to `main`, the job `anchors` shall
check the anchors, offline for a pull request and with signatures for a push,
and no step of the job `check` shall call `verify-anchors.sh` itself. Tests in
the suite that `check` runs do call it.

- Given `ci.yml`
- When the test reads the jobs
- Then `anchors` holds both checks, a checkout with full history, and no job
  condition, no `needs`, no `continue-on-error:` and no npm command, and
  no step of `check` names `verify-anchors`.

## §anchor-failure-blocks

If the job `anchors` does not succeed, the job `action` shall run and fail.

- Given `ci.yml`
- When the test reads the job `action`
- Then it needs `anchors`, has `if: always()`, and has a step that exits 1 when
  `needs.anchors.result` is not `success`.
