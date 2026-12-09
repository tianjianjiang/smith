---
status: accepted
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-workflow-docs-only — Workflow agents are documented as unchecked, not guarded

In the context of the `subagent-contract` check of `/smith-preflight`, which reads a ledger that only the `Agent` and `Task` tools write, facing agents spawned by the `Workflow` tool that the guard never sees, the decision is for stating that limit in the documents that describe the check, and against changing the guard to record or block `Workflow` calls, to achieve a verdict that no longer reads as coverage it lacks, accepting that a `Workflow` script without the contract sentence still runs.

**Context.** `SPAWN_TOOLS` in `smith-ctx-claude/scripts/subagent-contract-guard.mjs` lists `Agent` and `Task` only. A `Workflow` call carries inline `script`, `scriptPath` or a saved `name`, never the agent prompts, so a check can read only script text. An earlier record-only design (a `workflow-unchecked` ledger verdict) turned the append-only ledger into a permanent `FAIL`, which `smith-preflight/SKILL.md` turns into `NO-GO` with no route back, and it still printed `PASS` after a branch rename or switch. A check-and-block design (read the script, block when the contract text is absent) remains open and would also need a `Workflow` matcher registered in each profile's `settings.json`.

**Decision drivers.** Change the least; stay reversible; no `NO-GO` without a way to `GO`; no verdict that implies unchecked coverage.

**Considered options.**

- Documentation only: `smith-preflight/SKILL.md`, `smith-ctx-claude/references/HOOKS.md` and `smith-subagents/SKILL.md` name the `Workflow` channel as unchecked. Con: no enforcement.
- Record-only ledger entry: rejected, see Context.
- Check-and-block on the `Workflow` script: enforces text presence only, needs saved-workflow, plugin-workflow and `resumeFromRunId` resolution, and a settings registration outside this repository. Con: larger change, and a script that builds prompts from `args` passes.
- Accept the risk without a statement: leaves the `PASS` reading uncorrected.

**Decision outcome.** Chosen option: documentation only, because it removes the misleading reading at the lowest cost and leaves check-and-block open for a later change. The documents also state only what the [Claude Code hooks documentation](https://code.claude.com/docs/en/hooks) says: tool events of a subagent fire the configured hooks, and firing for agents started inside a `Workflow` run is not documented there.

**Consequences.** The guard, its tests and the ledger stay as they are. A `Workflow` agent is covered only by what the main thread pastes into its prompts and by guards that fire on tool calls, such as `personal-data-guard`. Check-and-block can supersede this record.
