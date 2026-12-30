---
status: accepted
date: 2026-12-22
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-22-durable-evidence-in-checkpoint — The checkpoint skill states where a task's scripts and evidence live

In the context of a cleanup or other task that spans sessions and relies on scripts and evidence, facing files that sit in a temporary folder and vanish before the next session, the decision is to state in `smith-checkpoint/SKILL.md` that these files live in a durable path and that the checkpoint records the path, and against leaving the rule in a personal rule file or in another skill, to achieve one public statement that every session loading the skill reads, accepting that the skill grows by one section.

**Context.** The checkpoint is what the next session reads. `smith-checkpoint/SKILL.md` says nothing about where the files a checkpoint cites are kept; `smith-validation/SKILL.md` "Checkpoint hygiene" inventories files a session created outside the repository.

**Decision drivers.** The rule concerns what a checkpoint records. A rule outside the repository is not available to other users of the skills. A rule is stated once.

**Considered options.**

- A section in `smith-checkpoint/SKILL.md`.
- A personal rule file only. Con: not part of the public skills.
- An addition to `smith-validation/SKILL.md` "Checkpoint hygiene". Con: that skill is about verification, and a checkpoint writer does not load it for this purpose.

**Decision outcome.** Chosen option: a section in `smith-checkpoint/SKILL.md`, because the checkpoint is where the path is recorded and read.

**Consequences.** A personal copy of the rule becomes a pointer to the skill. The scope of the section and its neighbours is decided in [2026-12-22-rule-text-scope](2026-12-22-rule-text-scope.md).
