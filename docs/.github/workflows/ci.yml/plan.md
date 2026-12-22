# Plan: check the actions lockfile in CI (from intent.md and spec.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `.github/workflows/ci.yml`: one step in the job `check`, right after the
  checkout, that runs `github/gh-actions-lock@verify/v0.5.1`.
- `.github/workflows/actions.lock`: written by `gh actions-lock`; it gains that
  action (workflow entry and dependency).
- `tests/.github/workflows/ci.yml.sh`: new, carries the scenarios of
  `spec.md` §lock-check-runs to §lock-check-is-locked.
- `docs/.github/workflows/ci.yml/`: these documents and the ADRs dated
  2026-12-22.

## Order of work

1. `docs(.github): document the lockfile check of ci.yml`: intent, spec, plan
   and ADRs.
2. `ci: check the actions lockfile in the job check`: the test (it fails
   first), the step, and the lockfile written by `gh actions-lock`.

## Risks

- The check reads the action repositories over the network, so a GitHub outage
  or rate limit fails `check` and, because `check` is required, blocks merges
  until it passes again.
- Dependabot may not bump the tag `verify/vX.Y.Z` like a release tag, or may
  not regenerate the lockfile in this repository. Proof 3 shows it on the first
  pull request; the remedy then is `gh actions-lock` on the branch.
- A new workflow file or a new `uses:` needs `gh actions-lock` before the
  push, or `check` fails.

## Proof

1. The test passes on the change and fails without it. Expected last line:
   `PASS: ci.yml lockfile check`; on the previous commit the first line is
   `FAIL: the job check has no step that runs github/gh-actions-lock at a
   verify/vX.Y.Z tag`.

   ```shell
   sh tests/.github/workflows/ci.yml.sh
   ```

2. The frozen mode accepts the tree and rejects a lockfile without the new
   entry. Expected: exit 0, then in a copy of the tree with the previous
   lockfile exit 1 and the line `Not pinned github/gh-actions-lock@verify/v0.5.1`.

   ```shell
   gh actions-lock --verify
   ```

3. After the merge. The first Dependabot pull request that bumps an action of
   `ci.yml` lists `.github/workflows/actions.lock` among its files and has the
   checks `check` and `action` succeeded. When it does not, `gh actions-lock`
   is run on its branch by a maintainer.

   ```shell
   gh pr list --author 'app/dependabot' --state all --json number,title
   gh pr view «number» --json files,statusCheckRollup
   ```

4. After the merge. The run of `check` on `main` shows the step "Check the
   actions lockfile" succeeded. Expected: `success`.

   ```shell
   gh run list --branch main --workflow CI --limit 1 --json databaseId
   gh run view «databaseId» --json jobs --jq '.jobs[] | select(.name == "check") | .steps[] | select(.name == "Check the actions lockfile") | .conclusion'
   ```

## Definition of done

Everything the repository requires of every change: `smith-dev` quality
gates, `smith-preflight` GO, and the `smith-review` receipt.
