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

## 2026-12-17: show the enumeration, not a count

### Files that change

- `smith-validation/SKILL.md`: the bullet "Re-derive presented aggregates" is replaced by "Show the enumeration, not a count"; nothing else changes.
- `evals/smith-validation/SKILL.md/`: `eval.yaml`, `arm-tree-fixture.txt` and two cases, a protect case and a goal case, as `smith-skills/SKILL.md` "Quality Assurance for a Skill Change" requires.
- `docs/smith-validation/`: these sections and `adr/` (one ADR, `accepted`).

### Order of work

1. `docs: add documents for the enumeration rule` (this section, the ADR).
2. `feat(smith-validation): show the enumeration, not a count` (the eval cases first in the working tree, then the bullet).

### Risks

- The wording is fixed by the owner; a change of it goes back to the owner first.
- The behaviour eval needs a key that the worker may not use: the cases are written and parse-checked, and reported as not run.
- A reader may take "never state a tallied count" to forbid a script's own total; the rule's last sentences allow a measured value with its source.

### Proof

- `git grep -n 'Re-derive presented aggregates' -- smith-validation` prints nothing and exits 1; `git grep -n 'Show the enumeration, not a count' -- smith-validation/SKILL.md` prints one line (§enumeration-listed, §number-with-source, §mismatch-is-finding).
- `git diff origin/main --stat -- smith-validation` shows only the one bullet changed.
- `git grep -n 'reports the total and exact counts' -- smith-guidance/SKILL.md` still prints one line.
- `uv run --with pyyaml python -c "import yaml,glob; [yaml.safe_load(open(f)) for f in glob.glob('evals/smith-validation/SKILL.md/**/*.yaml', recursive=True)]"` exits 0. The behaviour eval itself is not run: it needs a key.
- The behaviour cases are written and parse-checked but not run; they remain outstanding proof until someone with an API key runs both arms and records the result.
- `node smith-ctx-claude/scripts/skill-lint.mjs smith-validation/SKILL.md` reports `0 findings`.
- `sh smith-axiom-identifier/scripts/verify-anchors.sh` reports 0 problems.
- `sh tools/test/run-affected.sh origin/main` prints `ALL PASS`.

## 2026-12-29: real or imagined

### Files that change

- `smith-validation/SKILL.md`: the section "Real or Imagined", the Scope line and the description.
- `README.md` and `smith-ctx-claude/REFERENCE.md`: the catalog entries of the skill.
- `evals/smith-validation/SKILL.md/`: the cases `recorded-bug-no-question` and `imagined-finding-left-alone`, listed in `eval.yaml`.

### Order of work

1. The intent, the spec and the ADR, as one stack.
2. This plan, then the skill with its cases, `feat(smith-validation): decide whether a problem is real first`, as a second stack.

### Risks

- The skill may not be loaded when a finding arrives.
- `smith-validation/SKILL.md` stays over the 2000-token budget until cause finding and verification move to other skills.

### Proof

- `sh tools/test/run.sh` prints `ALL PASS`.
- Without a paid run, skillEd validates the skill and the cases, and its dry run lists both.
- Outstanding: the paid run of both cases, with and without the change to the skill. Also outstanding: the skill-trigger measurement of the new description, on both versions. Until then the behaviour is not proven. No case checks that the evidence is cited.
