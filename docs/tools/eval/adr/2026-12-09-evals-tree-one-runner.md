---
status: accepted
date: 2026-12-09
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-09-evals-tree-one-runner — Evaluations sit in evals/ at the path of their subject, run by tools/eval/

In the context of model evaluations kept among the tests in `smith-ctx-claude/scripts/tests/` with their records in a `records/` folder, facing the rule that tests and evaluations differ on purpose, the decision is a root `evals/` tree at the mirrored path of the file under evaluation, each record beside its evaluation, and one runner at `tools/eval/`, and against leaving evaluations in the tests tree, to achieve one entry point and a decided home for records, accepting that every reference to an old path changes.

**Context.** [2026-11-23-tools-and-tests-trees](../../test/adr/2026-11-23-tools-and-tests-trees.md) gives the tooling its `tools/` tree and the tests their `tests/` tree. `docs/tools/test/spec.md` says an evaluation belongs in a root `evals/` tree, run by a later `tools/eval/`. Evaluations call a model or an app, may cost money, and measure instead of pass or fail.

**Decision drivers.** A test and an evaluation are different things and sit apart; one path rule from subject to evaluation; a record found from its evaluation.

**Considered options.**

- Keep evaluations beside the tests. Pro: no change. Con: the test runner and the test folder meet files that are not tests.
- A root `evals/` tree mirroring the subject, records beside, one runner in `tools/eval/`. Pro: one rule, no table. Con: every reference changes.

**Decision outcome.** Chosen option: the root `evals/` tree. An evaluation of `«path»` lives in `evals/«path»/`; the record it writes sits in the same folder; `tools/eval/run.sh` lists and runs them.

**Consequences.** `smith-ctx-claude/scripts/tests/` holds no evaluation, record or evaluation fixture. The test runner never lists an evaluation. A later evaluation is added at the mirrored path of its subject.
