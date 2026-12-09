# smith-skills atomic and hierarchical names — Spec (the contract)

> The why is in `intent.md`; the decisions are in `adr/`; the order of work
> is in `plan.md`. The test is
> `smith-skills/scripts/tests/atomic-hierarchical-names.test.sh`; the rule
> is under "Critical Rules" in `smith-skills/SKILL.md`.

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
