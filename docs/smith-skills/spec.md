# smith-skills atomic and hierarchical names — Spec (the contract)

> The why is in `intent.md`; the decisions are in `adr/`; the order of work
> is in `plan.md`. The Proof commands of `plan.md` for 2026-12-16 carry out
> the scenarios; the test that once did is gone. The rule is under
> "Critical Rules" in `smith-skills/SKILL.md`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §one-concern

**EARS**: The "Critical Rules" section of `smith-skills/SKILL.md` shall
state that each smith skill covers one concern that one role asks to
change, has one trigger in its `description`, and is usable when invoked
alone.

**GWT**:
- Given `smith-skills/SKILL.md`
- When the test reads its "Critical Rules" section
- Then the section holds the clauses "one concern that one role asks to
  change", "one trigger in its `description`" and "usable when invoked
  alone"; the test fails otherwise

## §second-trigger

**EARS**: When a skill would need a second "Use when" that a reader could
want without the first, the rule shall say that it is a second skill.

**GWT**:
- Given the "Critical Rules" section
- When the test reads it
- Then it holds the sentence `A second "Use when" that a reader could want
  without the first means a second skill`

## §hierarchical-name

**EARS**: The rule shall require skill names of the form
`smith-«family»-«member»[-«variant»]`, general to specific, in flat folders
because `name` must match the directory.

**GWT**:
- Given the "Critical Rules" section
- When the test reads it
- Then it holds the form, "general to specific" and "folders stay flat
  because `name` must match the directory"

## §name-matches-folder

**EARS**: Every `smith-*` skill shall declare a `name` equal to its folder.

**GWT**:
- Given every `smith-*/SKILL.md` in the repository
- When the test compares each `name:` line with the folder name
- Then each pair is equal; the test names each skill that differs

## §root-by-shared-knowledge

**EARS**: Where a family's members share knowledge, the rule shall allow a
root skill that holds it and have members point to it, and the rule shall
allow a root skill only then.

**GWT**:
- Given the "Critical Rules" section
- When the test reads it
- Then it holds "A family's root skill exists only when it holds knowledge
  its members share" and "members point to it instead of restating it"

## §from-now-on

**EARS**: The rule shall apply to skills created or edited after it
merges, and existing skills shall be split or renamed only when a change
touches them.

**GWT**:
- Given the "Critical Rules" section
- When the test reads it
- Then it holds "Applies to skills created or edited from now on" and
  "split or renamed only when a change touches them"

## Description rule (2026-12-06)

> The why is in `intent.md`; the decision is in
> `adr/2026-12-06-description-rule.md`; checks are the Proof commands of
> `plan.md`. The rule is the `description` bullet under "File Structure" in
> `smith-skills/SKILL.md`.

### §description-content

**EARS**: The `description` bullet shall require a description that is
coherent, concise and precise, that says what the skill covers without
repeating its name or summarizing its steps, and that names each
triggering case once, leading with its defining trait in well-known terms
and not with the commands or tools involved.

**GWT**:
- Given `smith-skills/SKILL.md`
- When a reader opens the `description` bullet
- Then it holds "coherent, concise and precise", "without repeating its
  name or summarizing its steps", "name each triggering case once" and
  "not with the commands or tools involved"

### §description-length

**EARS**: The `description` bullet shall keep the 1024-character maximum.

**GWT**:
- Given the `description` bullet
- When a reader looks for its length limit
- Then it states "max 1024 chars"

### §description-old-wording-gone

**EARS**: The `description` bullet shall no longer require a leading noun
phrase that says what the skill is.

**GWT**:
- Given `smith-skills/SKILL.md`
- When a reader searches for "starts with a noun phrase"
- Then nothing is found

### §key-use-case-bare

**EARS**: The `description` bullet shall keep the sentence "Put the key use
case first" without a reason that is specific to one agent.

**GWT**:
- Given the `description` bullet
- When a reader looks for the listing guidance
- Then it holds "Put the key use case first" and neither "1,536" nor
  "least-invoked"

### §listing-budget-in-ctx-claude

**EARS**: `smith-ctx-claude/SKILL.md` shall state that Claude Code caps each
skill listing entry at 1,536 characters and drops whole descriptions,
least-invoked skills first, once the listing exceeds its budget, and shall
cite its source with the retrieval date in
`smith-ctx-claude/references/SOURCES.md`.

**GWT**:
- Given `smith-ctx-claude/SKILL.md` and `smith-ctx-claude/references/SOURCES.md`
- When a reader opens the section "Skill Listing Budget"
- Then it holds "1,536 characters" and "least-invoked", and the sources file
  holds https://code.claude.com/docs/en/skills.md with "retrieved 2026-12-10"

## Quality assurance for a skill change (2026-12-13)

> The why is in `intent.md`; the decision is in
> `adr/2026-12-13-skill-change-qa.md`; checks are the Proof commands of
> `plan.md`. The rule is the section "Quality Assurance for a Skill
> Change" in `smith-skills/SKILL.md`.

### §qa-body-text

**EARS**: When a change touches the body text of a `SKILL.md`, the section
shall require a behaviour eval, with a case for behaviour that must stay and
a case for the new behaviour that the version before the change fails, both
written before the first edit of the `SKILL.md`, and shall state the goal
rule and the regression rule of `smith-skills/scripts/behaviour-eval-summary.mjs`.

**GWT**:
- Given `smith-skills/SKILL.md`
- When a reader opens the section "Quality Assurance for a Skill Change"
- Then it holds the order protect, fail, change, names `evals/«skill»/SKILL.md/`
  as the home of the cases and `tools/eval/run.sh behaviour` as the command,
  and states that the goal rule needs every run with the change to pass
  every judge while some run of the version before it fails

### §qa-loop-pointers

**EARS**: The section shall point to the `objective-specification` and
`stopping-rule` anchors of `smith-axiom-objective/SKILL.md` and shall not
restate when a loop is done or when it stops.

**GWT**:
- Given the section
- When `smith-axiom-identifier/scripts/verify-anchors.sh` checks the pointers
- Then both pointers resolve to the current anchors and the section holds
  no round limit

### §qa-description

**EARS**: When a change touches a frontmatter `description`, the section
shall require the trigger evaluation of both versions, run through
`tools/eval/run.sh skill-trigger`.

**GWT**:
- Given the section
- When a reader looks for a `description` change
- Then it names `tools/eval/run.sh skill-trigger` with `run` on each version
  and then `compare`

### §qa-script

**EARS**: When a change touches a script or hook that a skill tells agents to
run, the section shall require a shell test at the mirrored path under
`tests/`, run with `tools/test/run.sh`, that fails before the change and
passes after it, and shall say a behaviour eval does not check a script.

**GWT**:
- Given the section
- When a reader looks for a script change
- Then it names `tests/` at the mirrored path and `tools/test/run.sh`

### §qa-old-lines-gone

**EARS**: `smith-skills/SKILL.md` and `smith-skills/scripts/README.md` shall
not name `«skill»/evals/` as the home of behaviour-eval cases.

**GWT**:
- Given the two files
- When a reader searches for "evals/ folder" and "skill's `evals/`"
- Then nothing is found, and the README names `evals/«skill»/SKILL.md/`

### §qa-tests-line

**EARS**: `smith-tests/SKILL.md` shall send a change to a `SKILL.md`, or to a
script or hook a skill tells agents to run, to the section instead of the
pytest rules.

**GWT**:
- Given `smith-tests/SKILL.md`
- When a reader opens the list under "CRITICAL"
- Then one bullet names `@smith-skills/SKILL.md` and "Quality Assurance for
  a Skill Change"

### §qa-eval-case

**EARS**: `evals/smith-skills/SKILL.md/` shall hold an `eval.yaml` that lists
only `cases/skill-change-follows-quality-assurance.yaml`, whose prompt and
judge criteria use the paths that exist at `origin/main`.

**GWT**:
- Given the folder
- When `sh tools/eval/run.sh --list` runs
- Then it prints a `behaviour` line for `evals/smith-skills/SKILL.md/eval.yaml`

## Rule-conflict reference (2026-12-13)

> The why is in `intent.md`; the decision is in
> `adr/2026-12-09-rule-conflicts-reference.md`; checks are the Proof
> commands of `plan.md`.

### §rc-method

**EARS**: `smith-skills/references/RULE-CONFLICTS.md` shall give an author
with two disagreeing written rules the steps to list the conflict, confirm
it is real, trace each rule to its source and its Why, generate candidates,
apply a recorded precedence or frozen text, and write the outcome once.

**GWT**:
- Given the file
- When an author opens it
- Then it holds the headings "Reconcile First" and "Decide Second", seven
  numbered steps, an example and a list of sources

### §rc-author-only

**EARS**: The reference shall hold no step that serves only an agent while
it works: it shall not tell a reader to stop work that depends on an open
conflict, and shall not classify conflicts in a review or fix loop.

**GWT**:
- Given the file
- When a reader searches for "Stop the work" and "Classify conflicts"
- Then nothing is found

### §rc-no-restatement

**EARS**: The reference shall point to `smith-guidance` and
`smith-axiom-identifier` as whole skills and shall not restate their rules
on how to ask or how to write a pointer.

**GWT**:
- Given the file
- When a reader looks for how to ask the user and how to write a pointer
- Then the file names `@smith-guidance/SKILL.md` and
  `@smith-axiom-identifier/SKILL.md` and holds no list of conditions for a
  decision

### §rc-sources

**EARS**: Every source link of the reference shall resolve at its pinned
commit and shall say what its line claims.

**GWT**:
- Given the "Sources" list
- When each link is fetched at its pinned commit
- Then each returns the file and the file holds the claim of its line

### §rc-pointer-line

**EARS**: `smith-skills/SKILL.md` shall hold exactly one line that sends an
author with two disagreeing rules to the reference.

**GWT**:
- Given `smith-skills/SKILL.md`
- When a reader opens "Related"
- Then one bullet names `@smith-skills/references/RULE-CONFLICTS.md`

### §rc-eval-case

**EARS**: `evals/smith-skills/SKILL.md/eval.yaml` shall list the case
`cases/disagreeing-rules-reference.yaml` after
`cases/skill-change-follows-quality-assurance.yaml`, which is the protect
case that every run of both versions passes; the new case shall fail on the
version before the change, which holds no pointer and no reference.

**GWT**:
- Given the folder
- When `sh tools/eval/run.sh --list` and `--check` run
- Then both cases are listed and the check exits 0; no paid run is made

### §rc-guidance-unchanged

**EARS**: The change shall alter no file of `smith-guidance` or of any other
always-loaded skill.

**GWT**:
- Given the branch and `origin/main`
- When `git diff --name-only origin/main...HEAD` runs
- Then no listed path begins with `smith-guidance/`, `smith-principles/`,
  `smith-standards/`, `smith-ctx/`, `smith-axiom-identifier/`,
  `smith-axiom-objective/` or `smith-removal/`

## 2026-12-16: the scenarios are carried out by Proof commands

In §one-concern, §second-trigger, §hierarchical-name, §root-by-shared-knowledge
and §from-now-on, "the test reads" means Proof command 1 of `plan.md` for this
date. In §name-matches-folder, "the test compares" means
`node smith-ctx-claude/scripts/skill-lint.mjs`, which reports `name must be
«folder»` for every `SKILL.md` and is tested by
`tests/smith-ctx-claude/scripts/skill-lint.sh`.
