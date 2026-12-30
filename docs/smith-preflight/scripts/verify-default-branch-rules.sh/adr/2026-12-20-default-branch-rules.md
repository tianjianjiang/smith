---
status: accepted
date: 2026-12-20
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-20-default-branch-rules — Preflight checks rule names, not values

In the context of keeping the default-branch protection of every repository that uses these skills alike, facing rules that live outside the repository and no wish for a ruleset file, a shared checker or an administrator token, the decision is for a preflight check that reads the rules of the repository it runs in, fails when a required rule name is missing and prints a differing value only as a note, and against a stored baseline, a list of repositories and a live comparison with other repositories, to achieve the same criteria everywhere without blocking a repository that is on its way, accepting that a value can drift without a failure.

**Context.** Branch protection is configured on GitHub, so nothing in a repository shows that a rule was removed. The skills apply to any repository, and repositories differ in age and in what they already have.

**Decision drivers.** One criterion for every repository; no new tool, file or token; the check reads only the repository it runs in; a repository migrating towards the baseline must still ship.

**Considered options.**

- Report the rules and always pass. Con: a removed rule goes unnoticed.
- A stored baseline or a list of repositories to compare with. Con: a desired-state file, and one repository changing breaks the others.
- Required names fail, values are notes. Con: a drifted value is not caught.

**Decision outcome.** Chosen option: required names fail, values are notes, because the names are what every repository shares and the values may differ with the state of the repository. The required names are `deletion`, `non_fast_forward`, `pull_request` and `required_signatures`, and `required_status_checks` once the default branch holds a workflow file. The recommended values are listed in `smith-preflight/SKILL.md`. The check fails when it cannot ask (no `gh`, not logged in, unreachable, unreadable answer) and is not applicable only without a GitHub remote.

**Consequences.** A repository without CI is not failed for the missing `required_status_checks`; the rule becomes required by itself when a workflow lands. A workflow file only approximates "has CI": a repository with only scheduled or release workflows reads as having CI, and CI that runs outside GitHub is missed. The check runs at ship time only.
