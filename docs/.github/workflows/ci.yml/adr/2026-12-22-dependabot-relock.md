---
status: proposed
date: 2026-12-22
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-22-dependabot-relock — Rely on Dependabot to update the lockfile

In the context of weekly Dependabot pull requests for `github-actions`, facing a lockfile check that fails a pull request which changes a `uses:` without the lockfile, the decision is to rely on Dependabot regenerating the lockfile entry and, when it does not, a maintainer runs `gh actions-lock` on the branch, and against a workflow that relocks and pushes, to achieve that no automation writes to a pull request branch, accepting that such a pull request waits for a maintainer.

**Context.** GitHub's page "Lock workflow dependencies" states that when Dependabot opens a version update for an action in an onboarded workflow, it also regenerates the matching lockfile entry in the same pull request, and leaves the lockfile alone for a workflow that is not onboarded. `ci.yml` is onboarded. This repository has not yet had such a pull request after the lockfile.

**Decision drivers.** No automated push to a branch; the least new machinery; the failing check shows the gap.

**Considered options.**

- Rely on Dependabot, relock by hand on failure. Pro: nothing to build. Con: a maintainer acts when Dependabot misses.
- A workflow that runs `gh actions-lock` and pushes to the branch. Pro: no manual step. Con: needs `contents: write`, and a bot commit that is not signed by the maintainer's key.

**Decision outcome.** Chosen option: rely on Dependabot. The first Dependabot pull request after the merge shows whether the lockfile changes with it (`plan.md` Proof 3).

**Consequences.** When Dependabot bumps `github/gh-actions-lock@verify/vX.Y.Z`, the CLI version bumps with it.
