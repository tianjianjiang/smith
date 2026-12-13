---
status: proposed
date: 2026-12-13
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-13-cases-staged-in-arm — The runner stages the cases into the arm's evals folder

In the context of cases that now sit in `evals/«skill»/SKILL.md/` of the head commit, facing skillEd that runs with the skill folder as working folder and takes an eval file path, the decision is that the runner copies the five case names into `evals/` of the arm's skill folder and passes `evals/eval.yaml` or `evals/baseline.eval.yaml` as before, and against giving skillEd a path into a cases folder of the arm tree, to achieve the least change to the call and to the fixture rule, accepting that the arm's skill folder holds a staged `evals/` folder that the ref's tree does not.

**Context.** [2026-12-13-cases-in-evals-tree](2026-12-13-cases-in-evals-tree.md) moves the cases. The runner built an arm by extracting the ref's tree without `«skill»/evals`, then extracting head's `«skill»/evals` back into it. The eval file is named relative to the skill folder, and `fixtures/` paths in a case and in `arm-tree-fixture.txt` resolve from the same place. A case file lists its case files relative to the skill folder, as `evals/cases/«name».yaml`. `skill-trigger.json` sits in the cases folder and is no case.

**Decision drivers.** Change the least; keep every refusal; skillEd must not read `skill-trigger.json` as a case; the arm tree of a ref holds no copy of the cases folder.

**Considered options.**

- Stage `eval.yaml`, `baseline.eval.yaml`, `arm-tree-fixture.txt`, `cases/` and `fixtures/` from head into `evals/` of the arm's skill folder. Pro: the skillEd arguments, `arms.txt` lines, relative fixture paths and the fixture rule stay as they are; an allowlist keeps `skill-trigger.json` out. Con: a staging step and a listing of head's folder.
- Extract the whole cases folder at its mirrored path into the arm tree and pass `../evals/«skill»/SKILL.md/eval.yaml`. Pro: no copy. Con: the eval file path, the `arms.txt` line and the fixture paths change, and `skill-trigger.json` sits beside the case where skillEd's own file discovery could reach it.

**Decision outcome.** Chosen option: stage the five names. The ref's tree is archived without `evals/«skill»/SKILL.md` and without `«skill»/evals`, so the staged folder is the only one in the arm; head's folder is listed with `git ls-tree` and only the five names that exist are archived into `evals/`, and a head without `eval.yaml` is refused with exit 2.

**Consequences.** `arm-tree-fixture.txt` keeps its meaning: it names a folder relative to the skill folder, which must lie under the staged `evals/fixtures/`. Any other file in the cases folder is never staged. A change to the five names is one constant in the runner.
