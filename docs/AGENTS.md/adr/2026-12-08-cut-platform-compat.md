---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-08-cut-platform-compat — Delete "Platform Compatibility" from AGENTS.md

In the context of an `AGENTS.md` that every harness reads, facing a "Platform Compatibility" section that lists which tools read the file natively and which need configuration, the decision is for deleting the section whole and against keeping a shortened list, to achieve a shared file that carries no list of harnesses, accepting that the list is no longer in the always-loaded file.

**Context.** [2026-11-28-cut-platform-sections](2026-11-28-cut-platform-sections.md) removed the Kiro and Cursor entries and left two lines, one for tools that read `AGENTS.md` natively and one for tools that need configuration. The list is a fact about other tools, not a rule for an agent.

**Decision drivers.** Shared content free of single-agent handling; every line of the always-loaded file is a rule for an agent; a short file.

**Considered options.**

- Delete the section whole. Pro: no harness list remains in shared content. Con: the two lines are lost from `AGENTS.md`.
- Keep the two lines. Pro: no change. Con: a list that goes stale stays in every session of every harness.

**Decision outcome.** Chosen option: delete the section whole, because it holds no rule for an agent.

**Consequences.** `AGENTS.md` names no harness in a compatibility list. The decision of 2026-11-28 on the Kiro and Cursor entries stands and is no longer needed to read the file.
