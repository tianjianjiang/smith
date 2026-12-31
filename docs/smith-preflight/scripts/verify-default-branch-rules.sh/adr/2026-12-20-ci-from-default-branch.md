---
status: proposed
date: 2026-12-20
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-20-ci-from-default-branch — A workflow is looked for on the default branch

In the context of requiring `required_status_checks` only where there is CI, facing the question where to look for a workflow file, the decision is to list `.github/workflows` of the default branch through `gh api`, and against reading the checked-out tree, to achieve a verdict about the branch the rules protect, accepting one more call when the rule is absent.

**Context.** The rules apply to the default branch. A pull request that adds the first workflow carries it in its own tree before the rule can exist.

**Decision drivers.** The verdict belongs to the protected branch; the pull request that adds CI must not fail its own preflight; no dependence on a clean tree or a fetched remote.

**Considered options.**

- The checked-out tree (`git ls-tree`). Con: the first-CI pull request fails, and an old branch without the workflow passes.
- The default branch through the API. Con: one more call.

**Decision outcome.** Chosen option: the API listing of the default branch, called only when `required_status_checks` is absent; an answer of 404 means no workflow; a `.yml` or `.yaml` file directly in the folder counts.

**Consequences.** Any failure of that call other than 404 fails the check. A file that is not a workflow but is named `.yml` there counts as one.
