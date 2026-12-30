---
status: accepted
date: 2026-12-24
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-6", "Claude:claude-opus-5-6"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-24-anchor-job — The anchor steps of ci.yml run in a job without pi

In the context of a job `check` that installs and runs pi, facing anchor steps that would run after that code in the same checkout, with a token on a push, the decision, made by the owner on 2026-12-24, is a job `anchors` for those steps, required through the job `action`, and against a change of the ruleset or of the step order, to achieve a verification that no npm code precedes and a failure of the offline check that still blocks a merge, accepting one more runner and checkout per run.

**Context.** The job `action` also checks the anchors of this repository offline, through the action under test. The test suite in the job `check` checks them offline as well, in the same job as code loaded from npm. In `ci.yml`, the signature check runs only on a push to `main`, after the merge. The ruleset requires the jobs `check` and `action` ([2026-12-17-required-checks](2026-12-17-required-checks.md)). GitHub reports a skipped job as "Success", also for a required check (https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-jobs-with-conditions), and skips a job whose `needs` failed unless its condition lets it run (https://docs.github.com/en/actions/how-tos/write-workflows/choose-what-workflows-do/use-jobs), both retrieved 2026-12-24.

**Decision drivers.** No npm code before the verification; a failed offline check blocks a merge; no ruleset change and no renamed job.

**Considered options.**

- A job `anchors` that `action` needs, with `if: always()` on `action` and a step that fails unless `anchors` succeeded. Pro: no setting changes. Con: `action` carries a result that is not its own.
- A job `anchors` added to the ruleset. Pro: the check is named on the pull request as required. Con: a setting to change in step with the merge.
- The anchor steps before the pi install in `check`. Pro: the smallest change. Con: they share a job with pi, and an anchor failure stops the tests.

**Decision outcome.** Chosen option: the job `anchors` behind `action`.

**Consequences.** A failed anchor check shows as a failed `anchors` and a failed `action`. A later change of the required jobs or of `needs` has to keep a failed `anchors` blocking the merge.
