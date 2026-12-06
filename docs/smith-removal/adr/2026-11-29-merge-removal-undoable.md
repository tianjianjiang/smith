---
status: accepted
date: 2026-11-29
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-11-29-merge-removal-undoable — One skill, smith-removal, replaces smith-undoable

In the context of the rules about erasing and shared state, facing `smith-undoable` and a separate removal target that each hold part of them, the decision is for one skill named `smith-removal` under one objective, and against keeping two skills or splitting it by activity, to achieve one place for every rule about actions that cannot be undone, accepting a larger file than `smith-undoable` was.

**Context.** `smith-undoable/SKILL.md` holds the undoable-operation rule. The erase rule in `smith-guidance/SKILL.md`, Chesterton's fence, the Trash rule, the standing-authorization rule and the no-bypass rule serve the same endpoint: no action that cannot be undone happens without a decision.

**Decision drivers.** Atomic and independent skills; one objective per skill; fewer places to keep in step.

**Considered options.**

- Keep `smith-undoable` and add a second skill for the rest. Pro: small files. Con: the rules share one objective and would need pointers to each other.
- Split by activity. Pro: each file is short. Con: the split follows the activity, not the objective.
- One skill. Pro: one objective, one place. Con: one larger file.

**Decision outcome.** Chosen option: one skill, `smith-removal`, made from `smith-undoable` by rename in the first unit, which then receives the other rules.

**Consequences.** Every reference to `smith-undoable` names `smith-removal`. The skill stays one skill when a reader finds several endpoints in it; that question is closed.
