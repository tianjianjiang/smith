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
  daf1a62:smith-guidance/references/IN-BAND-PROGRESS.md`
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

## 2026-12-21: rules for every message written for a reader

> The text is that of `smith-illocution/SKILL.md`, `smith-standards/SKILL.md`
> and `smith-slack/SKILL.md` in the change. `§rules-unchanged` still binds
> and now covers the section "Async, Background and Agent Runs".
> `§single-trigger` still binds as one "Use when" clause that holds the
> three cases of `§description-cases`.

## §every-message-rules

**EARS**: `smith-illocution/SKILL.md` shall hold a section "Every Message"
of three bullets: be concise and omit what the reader knows or was already
asked, ask each question once, give plain words first with a citation that
supports them and never replaces them.

**GWT**:
- Given `smith-illocution/SKILL.md`
- When Proof command 1 prints the section
- Then it has the three bullets and no other

## §description-cases

**EARS**: The `description` of `smith-illocution/SKILL.md` shall name
three cases in one "Use when" clause: drafting a message for the user to
send, reporting to the user, and reporting from an asynchronous, background
or agent run whose readers see message text only.

**GWT**:
- Given `smith-illocution/SKILL.md`
- When Proof command 2 prints the front matter
- Then `description` names the three cases and `name` is `smith-illocution`

## §standards-pointer

**EARS**: `smith-standards/SKILL.md` shall hold one section "Messages" of
one line that points to `@smith-illocution/SKILL.md`.

**GWT**:
- Given `smith-standards/SKILL.md`
- When Proof command 3 searches for `smith-illocution`
- Then one line, in the section "Messages", is printed

## §slack-pointer

**EARS**: The section "Voice & Structure" of `smith-slack/SKILL.md` shall
point to `@smith-illocution/SKILL.md` for content, shall keep a layout
line, and shall hold neither the line "Concise & fluent" nor the line "No
recap opener".

**GWT**:
- Given `smith-slack/SKILL.md`
- When Proof command 4 searches for the two removed headings and for the
  pointer
- Then the headings are absent and the pointer and the layout line are
  printed

## §catalog-description

**EARS**: The two lines of `smith-ctx-claude/REFERENCE.md` that name
`smith-illocution` shall carry the `description` of its `SKILL.md` word for
word.

**GWT**:
- Given the two files
- When Proof command 5 compares the description with the catalog lines
- Then each catalog line holds the description

## §message-cases

**EARS**: `evals/smith-illocution/SKILL.md/` shall hold one behaviour case
for each bullet of `§every-message-rules`; `evals/smith-slack/SKILL.md/` and
`evals/smith-standards/SKILL.md/` shall each hold one behaviour case and an
`eval.yaml`; `evals/smith-illocution/SKILL.md/skill-trigger.json` shall list
a message drafted for the user to send among the prompts that trigger.

**GWT**:
- Given the folders
- When Proof command 6 runs `sh tools/eval/run.sh --check` and `--list`
- Then the check exits 0 and the three skills are listed as behaviour and
  skill-trigger evaluations
