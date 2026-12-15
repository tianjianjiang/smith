---
status: proposed
date: 2026-12-15
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-15-keep-checkpointing-state — Keep the `checkpointing` state as it is

In the context of the state record of `smith-ctx-claude/scripts/ctx-reset-state.sh`, facing a checkpoint procedure that was abandoned and leaves the record in `checkpointing`, so that every later stop is allowed with the in-progress notice, the decision is to keep the state and its answer unchanged, and against a time limit on `checkpointing`, to achieve a checkpoint audit that no stop interrupts, accepting that an abandoned audit lets later stops through until a checkpoint is written.

**Context.** The state exists so that the audit rounds of `smith-checkpoint` are not interrupted by a stop that asks for a checkpoint again (`smith-ctx-claude/references/auto-context-reset/spec.md`, "Stop hook states": `checkpointing`, stop, allow). The way out exists: the next `checkpoint-written` event moves the record to `checkpointed`, and a stop with work since then moves it back to `idle`.

**Decision drivers.** Never interrupt a live audit; the least change; no new field.

**Considered options.**

- Keep the state. Pro: no code. Con: an abandoned audit is silent about the high context until a checkpoint is written.
- End `checkpointing` after a time limit. Con: needs a start time in the record, which it does not hold, and a limit that is a guess; a long audit would then be interrupted.

**Decision outcome.** Chosen option: keep the state. The exit, writing a checkpoint, is stated in the spec.

**Consequences.** The behaviour and the tests are unchanged. A person whose audit was abandoned writes a checkpoint, or types `/clear`.
