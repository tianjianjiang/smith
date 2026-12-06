---
status: proposed
date: 2026-12-07
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-07-review-pr-docs-diffs — Run review-pr on every diff with its agents

In the context of step 2 of `smith-review/SKILL.md`, the decision is for running `/review-pr` with every agent the diff calls for on every diff, and against running it only for code-bearing diffs, to achieve that a text-only diff is read by `comment-analyzer`, accepting that a docs-only round takes one more tool.

**Context.** Step 2 said to include `/review-pr`'s multi-agent pass for code-bearing diffs. With the agent list in the receipt (`2026-12-07-review-pr-agents`), the entry for a docs-only diff must either list agents or carry `NA:«reason»`. Step 2 was the only text that let a docs-only diff skip the tool.

**Decision drivers.** One rule for every diff; the agents listed in the receipt are the agents the diff calls for.

**Considered options.**

- Run `/review-pr` on every diff with each agent the diff calls for: `comment-analyzer` for any text change, `pr-test-analyzer` for a test change, `silent-failure-hunter` for error handling, `type-design-analyzer` for new types, `code-reviewer` always. Pro: the receipt entry and the step agree. Con: one more tool in a docs-only round.
- Keep it for code-bearing diffs only. Pro: no change. Con: the step and the receipt entry disagree for a docs-only diff.

**Decision outcome.** Chosen option: run it on every diff, because the receipt entry then names agents that were chosen by the same rule for every diff.

**Consequences.** A docs-only round lists at least `code-reviewer` and `comment-analyzer`, unless the entry carries `NA:«reason»`.
