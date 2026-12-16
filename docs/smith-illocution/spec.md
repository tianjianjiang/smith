# smith-illocution — Spec (the contract)

> The why is in `intent.md`, the order of work and Proof in `plan.md`. The
> text moved is that of `smith-guidance/references/IN-BAND-PROGRESS.md` at
> `origin/main` commit daf1a62.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §rules-unchanged

**EARS**: `smith-illocution/SKILL.md` shall contain the premise sentence
and the three numbered rules of the removed file with their words unchanged.

**GWT**:
- Given `smith-illocution/SKILL.md` and the removed file as `git show
  origin/main:smith-guidance/references/IN-BAND-PROGRESS.md`
- When Proof command 1 joins each text's wrapped lines and compares the
  premise paragraph and the three list items
- Then the two texts are equal

## §single-trigger

**EARS**: The `description` of `smith-illocution/SKILL.md` shall state one
triggering situation and shall not repeat the skill name.

**GWT**:
- Given `smith-illocution/SKILL.md`
- When Proof command 2 prints the front matter
- Then `name` is `smith-illocution` and `description` holds one "Use when"
  clause

## §file-removed

**EARS**: `smith-guidance/references/IN-BAND-PROGRESS.md` shall not exist
in the tree, and no file outside `docs/` shall name it.

**GWT**:
- Given the branch
- When Proof command 3 lists the file and searches for its name
- Then the file is absent and the search prints nothing

## §guidance-section-gone

**EARS**: `smith-guidance/SKILL.md` shall have no "In-Band Progress"
section.

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 4 searches for the heading
- Then nothing is printed

## §subagents-point-to-skill

**EARS**: `smith-subagents/SKILL.md` shall name `@smith-illocution/SKILL.md`
in its Prerequisites and in its Related list, in place of the removed file.

**GWT**:
- Given `smith-subagents/SKILL.md`
- When Proof command 5 searches for the skill name
- Then one line of Prerequisites and one line of Related are printed

## §catalog

**EARS**: The "Communication" row of the skill table in `README.md` shall
list `smith-illocution`.

**GWT**:
- Given `README.md`
- When Proof command 6 searches for the row
- Then one line holds `smith-slack` and `smith-illocution`

## §cases

**EARS**: `evals/smith-illocution/SKILL.md/` shall hold `eval.yaml` with
behaviour cases under `cases/` (one case that protects behaviour and goal
cases for each of the three rules) and a `skill-trigger.json`.

**GWT**:
- Given the folder
- When Proof command 7 runs `sh tools/eval/run.sh --list`
- Then the folder is listed as a behaviour and a skill-trigger evaluation
