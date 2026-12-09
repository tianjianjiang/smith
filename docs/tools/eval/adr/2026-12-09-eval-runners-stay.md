---
status: proposed
date: 2026-12-09
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-09-eval-runners-stay — The two existing runners stay in place and tools/eval/run.sh dispatches to them

In the context of two runners that already exist, `smith-ctx-claude/scripts/skill-trigger-eval.mjs` and `smith-skills/scripts/behaviour-eval.mjs` with its helpers, facing the need for one entry point, the decision is that `tools/eval/run.sh` is the entry point and passes arguments to them, and against moving them into `tools/eval/`, to achieve one entry point with the least change, accepting that two runners are not yet in the folder of their tooling.

**Context.** Both runners have tests, docs and an `erasing-calls.allowlist` entry at their current paths, and the behaviour-eval runner reads cases from a skill's own `evals/` folder, where none exist.

**Decision drivers.** Least change that gives one entry point; an undoable step; no change to the behaviour of a runner.

**Considered options.**

- Move both into `tools/eval/`. Pro: all tooling in one folder. Con: a larger diff and a change of the documents of the behaviour-eval tests.
- Keep them and dispatch from `tools/eval/run.sh`. Pro: no behaviour changes. Con: two runners remain outside `tools/eval/`.

**Decision outcome.** Chosen option: dispatch. Only the folder from which `skill-trigger-eval.mjs` reads its cases changes.

**Consequences.** A later change may move the runners into `tools/eval/`; the entry point's subcommands stay the same.
