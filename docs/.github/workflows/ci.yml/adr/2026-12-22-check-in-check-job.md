---
status: proposed
date: 2026-12-22
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-22-check-in-check-job — Put the lockfile check in the job check

In the context of a CI check of `actions.lock`, facing a ruleset that requires the jobs `check` and `action`, the decision is one step in the existing job `check`, and against a new job, to achieve that the check is required without a ruleset change, accepting that it shares the job's runner and time.

**Context.** [2026-12-17-required-checks](2026-12-17-required-checks.md) records that a renamed or added required job needs a changed ruleset in the same step.

**Decision drivers.** No ruleset change; the least new machinery; a fast failure.

**Considered options.**

- A step in `check`, right after the checkout. Pro: already required, fails before the tests run. Con: one more reason for `check` to fail.
- A new job. Pro: its failure is named apart. Con: it is required only after a ruleset change, and a new job name is not required by the ruleset today.

**Decision outcome.** Chosen option: a step in `check`, placed before the test step. A new job name is not needed.

**Consequences.** The step name "Check the actions lockfile" tells the failure apart in the run log.
