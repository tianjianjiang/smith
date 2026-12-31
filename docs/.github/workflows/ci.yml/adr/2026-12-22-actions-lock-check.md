---
status: accepted
date: 2026-12-22
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-22-actions-lock-check — CI checks the actions lockfile

In the context of a repository whose actions are pinned by `.github/workflows/actions.lock`, facing a lockfile that only a maintainer's tool writes and that nothing verifies, the decision is that CI checks the lockfile on every pull request and every push to `main`, and against leaving the check to the maintainer's machine, to achieve that a lockfile that is incomplete or points at an unverified commit never reaches `main`, accepting that CI now depends on GitHub's API being reachable.

**Context.** `.github/workflows/actions.lock` is written by `gh actions-lock` and has been checked only by the runner at job start. A pull request can change a `uses:` line without the lockfile, or move a locked commit.

**Decision drivers.** A pin that is checked before merge; the least new machinery; the same method usable in other repositories.

**Considered options.**

- Check the lockfile in CI. Pro: the drift fails the pull request. Con: a network dependency in a required job.
- Check it by hand or in a pre-commit hook only. Pro: no CI dependency. Con: a pull request from any other machine is unchecked.

**Decision outcome.** Chosen option: check in CI. How is in [2026-12-22-verify-mode](2026-12-22-verify-mode.md), [2026-12-22-verify-action](2026-12-22-verify-action.md) and [2026-12-22-check-in-check-job](2026-12-22-check-in-check-job.md).

**Consequences.** A failing check blocks the merge until the lockfile is fixed. The Dependabot case is in [2026-12-22-dependabot-relock](2026-12-22-dependabot-relock.md).
