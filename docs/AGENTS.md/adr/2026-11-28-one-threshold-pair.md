---
status: accepted
date: 2026-11-28
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-11-28-one-threshold-pair — One context threshold pair for every harness

In the context of context management across agents, facing thresholds that differ per harness (50% and 60%, 60% to 70%, 70% and 80%), the decision is for one pair, Warning 50% and Critical 60%, for every harness and against per-harness pairs, to achieve a rule that is harness-independent and leaves room to checkpoint, accepting that a harness that compacts later gets the earlier pair.

**Context.** The checkpoint procedure needs context left to run its audit rounds. A Critical level at the point where a harness compacts on its own leaves none.

**Decision drivers.** Thresholds unified and harness-independent; compatible with the checkpoint procedure; the numbers that the Claude Code hooks already enforce.

**Considered options.**

- Warning 50% and Critical 60%. Pro: the most conservative pair, already enforced by the hooks of `smith-ctx-claude`. Con: no measured basis for the two numbers.
- Warning 70% and Critical 80%. Pro: later reset. Con: Critical meets the automatic compaction of one harness, so no room remains to checkpoint.
- Absolute token counts. Pro: independent of the window size. Con: windows differ from harness to harness and model to model, and no measurement backs a count.

**Decision outcome.** Chosen option: Warning 50% and Critical 60%, because it is the only pair that leaves room to checkpoint before Critical and that the hooks already enforce. `smith-ctx/SKILL.md` is its one home; other files point to it or state it without platform names.

**Consequences.** `AGENTS.md` and `smith-skills/SKILL.md` lose their per-harness percentages. The retired Kiro and Cursor skills keep their old numbers in the retirement folder only.
