---
status: proposed
date: 2026-12-15
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-15-no-plan-state-handover — Hand no plan state to the successor

In the context of a successor that is a new process and so finds no plan-state record of its directory, the decision is to hand it no plan state, and against copying the earlier process's record, to achieve a successor that takes its plan from the checkpoint it restores, accepting that a checkpoint written without a plan names none.

**Context.** [2026-12-06-plan-state-per-session](../../lib-context.sh/adr/2026-12-06-plan-state-per-session.md) keys the plan state by process and directory, so a successor finds no record. The checkpoint already names the plan: `smith-checkpoint/scripts/write-checkpoint.sh` writes `**Plan**: «path»` and a first Related entry `- Plan: «path»`, taking the path from `plan=` or from the writing process's own plan state. The successor's restore prompt, built by `launch_successor` in `smith-ctx-claude/scripts/enforce-clear.sh`, names the checkpoint by label and the command that reads it. When the checkpoint names no plan, `newest_adoptable_plan` of `smith-ctx-claude/scripts/lib-plan.sh` serves.

**Decision drivers.** The least change; no second source of the plan path; no new file or field.

**Considered options.**

- Hand over nothing. Pro: no code; one source, the checkpoint.
- Copy the plan-state record to the successor's key. Con: the successor's process id is not known to the hook when it launches, and the record would be a second source that can disagree with the checkpoint.
- Put the plan path in the restore prompt. Con: a second source of the same fact.

**Decision outcome.** Chosen option: hand over nothing.

**Consequences.** No code changes. A successor whose checkpoint names no plan may adopt the newest adoptable plan, which with several plans in one scope can be another one.
