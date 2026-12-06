---
status: accepted
date: 2026-11-28
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-11-28-cut-platform-sections — Cut platform detection and Kiro Terminal from AGENTS.md

In the context of an always-loaded `AGENTS.md`, facing sections that detect one harness and give terminal limits for another, the decision is for removing "Platform Context (Load First)", "Kiro Terminal" and the Kiro and Cursor entries of "Platform Compatibility" and against keeping a harness branch in shared content, to achieve a shared file that holds nothing for a single agent, accepting that Kiro and Cursor users lose the terminal limits.

**Context.** The repository supports Claude Code and, soon, pi. Cursor and Kiro are retired by commit 37233b9e. Content for one agent lives in that agent's skill, which triggers by its own description.

**Decision drivers.** Shared content free of single-agent handling; no pointer to a retired skill; a short always-loaded file.

**Considered options.**

- Remove both sections and the two names. Pro: no single-agent text remains. Con: the Kiro terminal limits are lost.
- Keep a detection section with the Claude Code line only. Pro: the platform skill is named. Con: single-agent handling stays in shared content, and the skill triggers by description without it.

**Decision outcome.** Chosen option: remove both sections and the two names, because shared content holds nothing for one agent. The threshold line of "Proactive Context Management" states the pair of [2026-11-28-one-threshold-pair](2026-11-28-one-threshold-pair.md) and says that the reset command is in the agent's own skill.

**Consequences.** "Checkpoint & Reload Prerequisites", "Claude Code Skills Integration" and the Serena preference stay until a decision covers them.
