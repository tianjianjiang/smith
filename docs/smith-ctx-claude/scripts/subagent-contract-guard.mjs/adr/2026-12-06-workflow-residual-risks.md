---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-workflow-residual-risks — Runtime identity reads and the read-only role gap stay outside this guard

In the context of `Workflow` agents that the contract guard does not check, facing two failure modes that no change to that guard removes, the decision is for treating runtime identity reads (an agent reads a git author or environment value) as a risk of its own that covers every spawn channel, and for accepting the read-only role gap for `Workflow` agents, to achieve a guard whose scope matches what it can see, accepting that both remain open.

**Context.** No hook sees a read, so a runtime identity read passes on the `Agent` channel as well as the `Workflow` channel. `personal-data-guard` blocks a tool call that spells out a protected string and does not cover a value assembled at run time. A `Workflow` agent has no declared role, so an editor and a reader cannot be told apart, and many such agents edit by design; `branch-guard` and the harness worktree guard bound the damage.

**Decision drivers.** A guard's scope follows what its hook input shows; do not add what was not asked for.

**Considered options.**

- Own risk item for runtime identity reads, acceptance of the role gap. Con: neither is fixed here.
- Fold both into this guard. Con: the guard has no input that shows either.

**Decision outcome.** Chosen option: the first, because neither failure mode is reachable from `subagent-contract-guard.mjs`. The first stays an open risk for a separate change.

**Consequences.** `intent.md` lists both under Out of scope. The documents state the `Workflow` limit and make no claim about reads or roles.
