---
status: accepted
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-4-6"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-delegation-interactivity-home — The delegation interactivity criterion lives in smith-ctx as its own section

In the context of a delegated task that encountered an interactive step the delegate could not complete, facing the choice of where the general criterion lives, the decision is to place it in `smith-ctx/SKILL.md` as a "Delegation Interactivity" section, and against `smith-subagents/SKILL.md` and against a new skill, to reach the reader at the moment of the delegation decision, accepting 54 additional cl100k_base tokens in the always-loaded skill.

**Context.** The existing delegation criteria in `smith-ctx/SKILL.md:24` and `smith-ctx-claude/REFERENCE.md:260-269` are context-cost criteria only. No rule weighs whether the task may need the user. `smith-subagents/SKILL.md` triggers "when about to spawn a subagent", after the delegation decision.

**Decision drivers.** The reader meets the criterion before choosing any delegation mechanism; `smith-ctx` is always loaded; `smith-subagents` loads only on spawn. A new skill `smith-delegation` (PROV-O `prov:Delegation`, `http://www.w3.org/ns/prov#Delegation`) would split the delegation concern across three skills.

**Considered options.**

- `smith-ctx/SKILL.md` as its own section (chosen).
- `smith-subagents/SKILL.md` (triggers too late; a worker-bound reader never sees it).
- A new skill `smith-delegation` (splits the concern).

**Decision outcome.** Chosen option: the first. Token impact: 446 to 500 cl100k_base.

**Consequences.** `smith-subagents/SKILL.md` carries a spawning rule that restates the criterion for the spawn-time reader. Harness-specific mechanics go to `smith-ctx-claude` and `smith-ctx-orca`.
