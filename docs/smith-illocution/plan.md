# Plan: smith-illocution (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-illocution/SKILL.md` (new).
- `smith-guidance/references/IN-BAND-PROGRESS.md` (removed).
- `smith-guidance/SKILL.md`: the "In-Band Progress" section.
- `smith-subagents/SKILL.md`: Prerequisites and Related.
- `README.md`: the "Communication" row.
- `evals/smith-illocution/SKILL.md/` (new): `eval.yaml`, `cases/`,
  `skill-trigger.json`.
- `docs/smith-illocution/`: these documents and the ADRs.
- `docs/smith-guidance/` holds no text about these rules, so it is not
  changed.

## Order of work

1. `docs(smith-illocution): add intent, spec, plan and decisions`.
2. Cases first, then the skill, the removal of the file and the pointer
   changes in one commit
   (`feat(smith-illocution): move in-band progress rules to a skill`).
   The owner sees the new and changed skill sentences before this commit.

## Risks

- `smith-guidance/SKILL.md` stays over its 2,000-token budget; the change
  only shrinks it (recorded in the pull request).
- A new skill has no earlier version, so a behaviour run has no baseline
  for the skill itself and is reported incomplete, not passed.
- Behaviour and trigger cases need a model run; they are written, not run,
  where no API access exists.

## Proof

Run in the repository root.

1. Join the wrapped lines of the premise and the three items of
   `git show origin/main:smith-guidance/references/IN-BAND-PROGRESS.md` and
   of `smith-illocution/SKILL.md` (for example with `tr '\n' ' '` and
   `tr -s ' '`) and compare them with `diff`: no difference for the text
   from "In async" to "the path".
2. `sed -n 1,5p smith-illocution/SKILL.md` prints the name and one
   description with one "Use when" clause.
3. `test ! -e smith-guidance/references/IN-BAND-PROGRESS.md && echo gone`
   prints `gone`; `git grep -n IN-BAND-PROGRESS -- ':!docs'` prints nothing.
4. `git grep -n 'In-Band Progress' -- smith-guidance/SKILL.md` prints
   nothing.
5. `git grep -n 'smith-illocution' -- smith-subagents/SKILL.md` prints two
   lines.
6. `git grep -n 'smith-illocution' -- README.md` prints the Communication
   row.
7. `sh tools/eval/run.sh --list` lists the behaviour and skill-trigger
   evaluations of `smith-illocution`; `sh tools/eval/run.sh --check` exits 0.
8. Token counts (cl100k_base) of `smith-guidance/SKILL.md` and
   `smith-subagents/SKILL.md` are not above those at `origin/main`.
9. `sh tools/test/run-affected.sh origin/main`, and
   `sh tools/test/run.sh --all` to the end when a catalog or JSON file
   changes.
10. With model access: `sh tools/eval/run.sh skill-trigger run --source
    worktree --out «new file.jsonl» --only smith-illocution` and
    `sh tools/eval/run.sh behaviour --out «empty folder outside any work
    tree» --source «git ref of the change» --baseline origin/main
    smith-illocution`; report any case marked incomplete.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
