# Plan: smith-validation names the subagent tool Agent (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is corrected in the same commit.

## Files that change

- `smith-validation/SKILL.md`: the tool name.
- `docs/smith-validation/`: these documents. No ADR: the change records no decision that outlives it.

## Order of work

1. `docs: add intent, spec and plan for the Agent tool name`.
2. `fix: name the subagent tool Agent in four skill files`.

## Risks

The word "Task" also names a task list or an ordinary task; only the tool name changes.

## Proof

- `git grep -c 'Task tool' -- smith-validation/SKILL.md` prints nothing and exits 1 (§subagent-tool-name).
- `git grep -c 'Agent tool' -- smith-validation/SKILL.md` prints `smith-validation/SKILL.md:1`.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-09: debugging loop pointers

The "Debugging Loop" section of `smith-validation/SKILL.md` points
to the objective anchors. The plan is in
[`docs/smith-tests/plan.md`](../smith-tests/plan.md) under the same date.
