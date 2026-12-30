---
status: proposed
date: 2026-12-22
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-22-verify-action — Run the check with the extension's own action

In the context of a CI check of `actions.lock`, facing the need to get the extension onto a GitHub-hosted runner reproducibly, the decision is the extension's `verify` action pinned at `github/gh-actions-lock@verify/v0.5.1`, and against `gh extension install` in a `run` step, to achieve a pinned, checksum-verified binary without a second installation path, accepting a third-party action in the workflow.

**Context.** The extension's repository ships `action.yml` and `verify/README.md`: each stable release `vX.Y.Z` gets a tag `verify/vX.Y.Z` that runs that CLI version, checked against `checksums.json`. The README recommends this action for CI.

**Decision drivers.** Reproducible; no unpinned download; one pin to review; the pin recorded in the lockfile it checks.

**Considered options.**

- The `verify` action. Pro: version and checksums travel with the tag; Dependabot bumps the tag and so the CLI. Con: a third-party action, which the lockfile records as a dependency like `actions/checkout`.
- `gh extension install github/gh-actions-lock --pin v0.5.1` in a `run` step. Pro: no third-party action step. Con: a separate install line to maintain, and Dependabot does not see it.

**Decision outcome.** Chosen option: the `verify` action, recorded in `actions.lock` by `gh actions-lock` as commit `5fa07d19c267d19e29f4341f10fdf7f516375038`.

**Consequences.** The check's own action is pinned by the lockfile it verifies, so a change of its commit shows in the pull request diff.
