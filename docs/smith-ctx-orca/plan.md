# Plan: smith-ctx-orca (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-ctx-orca/SKILL.md` (new).
- `README.md`: the "Context" row.
- `evals/smith-ctx-orca/SKILL.md/skill-trigger.json` and behaviour cases
  (new).
- `docs/smith-ctx-orca/`: these documents and the ADR.

## Order of work

1. `docs(smith-ctx-orca): add intent, spec and plan` (layer 1).
2. Cases first, then `feat(smith-ctx-orca): start a successor in an Orca host`
   with the README row (layer 3 of the stack in `docs/smith-ctx/plan.md`).

## Risks

- A later Orca release may rename a flag; the skill names its version so a
  reader can compare.
- A new skill has no earlier version, so a behaviour run has no baseline and
  is reported incomplete, not passed.

## Proof

Run in the repository root.

1. `for f in $(grep -E '^[0-9]+\. ' smith-ctx-orca/SKILL.md | grep -o -E -- '--[a-z-]+' | sort -u); do orca agent launch --help | grep -q -E -- "(^|[[:space:]])$f([[:space:]]|$)" && echo "ok $f" || echo "MISSING $f"; done`
   prints `ok` for each flag and no `MISSING` (whole flag names only);
   `grep -n -F 'the resume instruction of the Reload block' smith-ctx-orca/SKILL.md`
   prints the launch step.
2. `grep -n -E '^[0-9]+\. ' smith-ctx-orca/SKILL.md` prints the Reload block
   step before the launch step.
3. `git grep -n -F 'Orca 1.4.310' -- smith-ctx-orca/SKILL.md` prints one line
   and `orca --version` prints `1.4.310` or later.
4. `git grep -l -i orca -- '*SKILL.md'` prints `smith-ctx-orca/SKILL.md` only.
5. `git grep -n -F '`smith-ctx-orca`' -- README.md` prints the Context row.
6. `sh tools/eval/run.sh skill-trigger run --source worktree --out «new file.jsonl» --only smith-ctx-orca`,
   and `sh tools/eval/run.sh behaviour --out «empty folder outside any work tree» --source «git ref of the change» --baseline origin/main smith-ctx-orca`
   (report any case marked incomplete).
7. `sh tools/test/run-affected.sh origin/main`, and
   `sh tools/test/run.sh --all` to the end when a catalog or JSON file
   changes.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-17 — Worker interactive-authentication channel

### Files that change

- `smith-ctx-orca/SKILL.md`: one new section "Reaching the User".
- `docs/smith-ctx-orca/`: these documents.

### Order of work

1. `docs(smith-ctx-orca): intent, spec, plan for worker interactive-auth channel`
2. The skill change, together with the other skills of this package.

### Risks

- None specific; the section states an Orca capability.

### Proof

12. `git grep -c 'Reaching the User' -- smith-ctx-orca/SKILL.md && git grep -c 'orca orchestration ask' -- smith-ctx-orca/SKILL.md`
    Expected: at least 1 each.

### Definition of done

Per `smith-dev`, `smith-preflight` and `smith-review`.
