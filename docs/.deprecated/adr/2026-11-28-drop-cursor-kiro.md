---
status: accepted
date: 2026-11-28
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-11-28-drop-cursor-kiro — Retire the Cursor and Kiro skills

In the context of the platform skills, facing a repository whose supported agents are Claude Code and, soon, pi, the decision is for retiring `smith-ctx-cursor` and `smith-ctx-kiro` and against keeping them live, to achieve a skill set that names only supported agents, accepting that Cursor and Kiro users lose their platform rules.

**Context.** The repository carries one context skill per platform. Cursor and Kiro are no longer supported platforms.

**Decision drivers.** No skill for an unsupported platform among the live skills; no pointer to an unmaintained skill.

**Considered options.**

- Retire both skills. Pro: the live set matches the supported agents. Con: Cursor and Kiro users lose their rules.
- Keep both skills. Pro: no change. Con: unmaintained rules stay indexed as live.

**Decision outcome.** Chosen option: retire both skills, because only supported platforms keep a live skill. The skills move whole to a retirement folder at the repository root, whose form a later record fixes.

**Consequences.** Kiro-only facts that live files still held, such as the Serena native-tool note, leave with the skill.
