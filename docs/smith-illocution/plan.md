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
   `git show daf1a62:smith-guidance/references/IN-BAND-PROGRESS.md` and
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

## 2026-12-21: rules for every message written for a reader (from the dated section of intent.md)

### Files that change

- `smith-illocution/SKILL.md`: description, title, Scope, section "Every
  Message"; the in-band text moves under its own heading.
- `smith-standards/SKILL.md`: section "Messages".
- `smith-slack/SKILL.md`: "Voice & Structure".
- `smith-ctx-claude/REFERENCE.md`: two catalog lines.
- `evals/smith-illocution/SKILL.md/`: three cases, `eval.yaml`,
  `skill-trigger.json`.
- `evals/smith-slack/SKILL.md/` and `evals/smith-standards/SKILL.md/`: one
  case and an `eval.yaml` each.
- `docs/smith-illocution/`: this section of the documents and two ADRs.

### Order of work

1. `docs(smith-illocution): add message rules intent, spec, plan, ADRs`.
2. Cases, then the skill texts and the catalog lines in one commit
   (`feat(smith-illocution): add rules for every message for a reader`).

### Risks

- The description lists no channel, so an ordinary reply may not trigger the
  skill. The line in `smith-standards/SKILL.md` covers that case in every
  session.
- `smith-standards/SKILL.md` grows by one section.
- Behaviour and trigger cases need a model run; they are written and
  parse-checked, not run, where no API access exists.

### Proof

Run in the repository root.

1. `sed -n '/^## Every Message/,/^## Async/p' smith-illocution/SKILL.md`
   prints the heading and three bullets.
2. `sed -n 1,5p smith-illocution/SKILL.md` prints the name and a
   description with one "Use when" clause that names the three cases.
3. `git grep -n 'smith-illocution' -- smith-standards/SKILL.md` prints one
   line, under the heading "Messages".
4. `git grep -n 'Concise & fluent\|No recap opener' -- smith-slack/SKILL.md`
   prints nothing, and `git grep -n 'smith-illocution' --
   smith-slack/SKILL.md` prints the content line.
5. `git grep -c 'Writing messages for a reader. Use when drafting' --
   smith-illocution/SKILL.md smith-ctx-claude/REFERENCE.md` prints 1 and 2.
6. `sh tools/eval/run.sh --check` exits 0, and `sh tools/eval/run.sh --list`
   lists the behaviour and skill-trigger evaluations of the three skills.
7. Token counts (cl100k_base) of `smith-standards/SKILL.md`,
   `smith-illocution/SKILL.md` and `smith-slack/SKILL.md` before and after
   are recorded in the pull request.
8. `sh tools/test/run.sh`, and `sh tools/test/run.sh --all` to the end.
9. With model access: `sh tools/eval/run.sh skill-trigger run --source
   worktree --out «new file.jsonl» --only smith-illocution` and the
   behaviour run of `§message-cases`; report any case marked incomplete.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
