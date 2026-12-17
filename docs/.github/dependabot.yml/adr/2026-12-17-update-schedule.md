---
status: proposed
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-update-schedule — Dependabot checks the actions once a week

In the context of a workflow that uses one action, facing releases that arrive at no fixed rhythm, the decision is `schedule.interval: "weekly"` for the ecosystem `github-actions`, and against `daily` and `monthly`, to achieve at most one batch of update pull requests per week, accepting that a release waits up to a week before its pull request opens.

**Context.** `schedule.interval` is a required key of `.github/dependabot.yml`. GitHub's guide for actions (https://docs.github.com/en/code-security/dependabot/working-with-dependabot/keeping-your-actions-up-to-date-with-dependabot) uses `weekly` in its example. Dependabot also applies a cooldown of 3 days by default, so a release is not proposed on the day it is published.

**Decision drivers.** The fewest pull requests to review, the fewest keys, a value that can be changed in one line.

**Considered options.**

- `weekly`. Pro: the documented example, a low review load. Con: up to a week of delay.
- `daily`. Pro: the shortest delay. Con: more pull requests for one action.
- `monthly`. Pro: the fewest pull requests. Con: a fix can wait a month.

**Decision outcome.** Chosen option: `weekly`. The keys `open-pull-requests-limit`, `cooldown` and `groups` are left out, so Dependabot's defaults apply.

**Consequences.** Changing the rhythm is a one-line edit of `.github/dependabot.yml`.
