---
status: accepted
date: 2026-12-13
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-13-cases-in-evals-tree — Behaviour-eval cases live in evals/«skill»/SKILL.md/

In the context of the behaviour-eval runner reading the cases of a skill from the skill's own `evals/` folder, facing the root `evals/` tree that holds every other evaluation, the decision is that the cases of skill `«skill»` live in `evals/«skill»/SKILL.md/`, and against keeping a `evals/` folder inside each skill, to achieve one home for evaluations and a place the lister finds, accepting that the runner must bring those cases into the arm for skillEd.

**Context.** [2026-12-09-evals-tree-one-runner](../../../../tools/eval/adr/2026-12-09-evals-tree-one-runner.md) puts each evaluation at `evals/«mirrored path of the file under evaluation»/`. A behaviour evaluation evaluates the `SKILL.md` of a skill, and `evals/«skill»/SKILL.md/skill-trigger.json` already sits there. The runner still read `«skill»/evals/`, where no case exists.

**Decision drivers.** Tests and evaluations stay in separate trees; one path rule from subject to evaluation; the runner finds cases without a table.

**Considered options.**

- Keep `«skill»/evals/` inside each skill. Pro: no runner change. Con: a second home for evaluations, and a folder of cases inside the skill that an arm tree has to strip.
- `evals/«skill»/SKILL.md/`. Pro: the rule of the evals tree, beside `skill-trigger.json`. Con: the runner changes.

**Decision outcome.** Chosen option: `evals/«skill»/SKILL.md/`. The runner reads `eval.yaml`, `baseline.eval.yaml`, `arm-tree-fixture.txt`, `cases/` and `fixtures/` there, from the head commit.

**Consequences.** No `«skill»/evals/` folder is read. `tools/eval/run.sh --list` lists the case files of this folder as kind `behaviour`. The cases of other branches are ported to this folder in packages of their own.
