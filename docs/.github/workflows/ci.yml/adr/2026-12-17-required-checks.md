---
status: proposed
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-required-checks — The default branch requires the jobs check and action to succeed

In the context of a default branch whose only ruleset requires signed commits, facing consumers who pin tags that are cut from that branch, the decision is a ruleset that requires the jobs `check` and `action` of `ci.yml` to succeed before a commit reaches `main`, and against leaving CI advisory, to achieve that every commit a tag can name has passed the tests and the action's own test, accepting that a failing or slow `check` blocks every merge and that no actor can bypass the rule.

**Context.** `gh api repos/tianjianjiang/smith/rules/branches/main` lists only `required_signatures`; classic branch protection is absent. `ci.yml` runs on every pull request and on every push to `main`. A required status check in a ruleset has to name a job that has run before, so the ruleset follows the first successful run of the job `action` on `main`.

**Decision drivers.** A released commit has passed CI; the least new machinery; a setting that can be switched off again.

**Considered options.**

- A new ruleset with `required_status_checks` for `check` and `action`. Pro: one call, reversible by setting its enforcement to disabled. Con: a required check also bars a direct push to `main`.
- Leave CI advisory and check the run before each tag. Pro: no setting. Con: a commit can reach `main` with a failing check.

**Decision outcome.** Chosen option: the ruleset, applied after the job `action` has succeeded on `main` once. `strict_required_status_checks_policy` is false, so a branch need not be up to date to merge.

**Consequences.** A renamed job needs a changed ruleset in the same step. Disabling the ruleset's enforcement undoes it.
