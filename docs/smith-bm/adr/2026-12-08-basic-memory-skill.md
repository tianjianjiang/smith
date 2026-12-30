---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-08-basic-memory-skill — Basic-Memory has its own skill, smith-bm

In the context of `smith-checkpoint` holding Basic-Memory commands, behaviour and version facts beside its own procedure, facing a tool that is not an agent and that other skills also name, the decision is a skill `smith-bm` that holds those facts, as `smith-serena` does for Serena, to achieve one home for each tool's facts with `smith-checkpoint` keeping the backend-neutral procedure, accepting that a reader of `smith-checkpoint` follows a pointer for the facts of a backend.

**Context.** About 41 lines of `smith-checkpoint/SKILL.md` name Basic-Memory or `bm`, among steps that belong to the checkpoint script. `smith-serena/SKILL.md` also describes Basic-Memory's store in one bullet. Tools and MCP services are not a specific agent, so each has its own skill.

**Decision drivers.** A fact has one home. The name stays short and follows Basic-Memory's own namespace `bm`. Steps that only the checkpoint script performs stay with the script's skill.

**Considered options.**

- Keep the facts in `smith-checkpoint`. Con: every other reader of Basic-Memory has no skill to load.
- `smith-basic-memory`. Con: the name is long, and Basic-Memory uses `bm` as its namespace.
- `smith-bm`.

**Decision outcome.** Chosen option: `smith-bm`. It states what Basic-Memory does; `smith-checkpoint` states only what its script does with it and points to `smith-bm` and `smith-serena`; the Serena relocation procedure stays in `smith-checkpoint` because it is the script's procedure.

**Consequences.** A change of Basic-Memory behaviour is edited in `smith-bm` only. Locators into Basic-Memory are commit-pinned URLs of the release the skill names, and a new release means re-checking them.
