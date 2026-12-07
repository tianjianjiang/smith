# smith-removal — Spec (the contract)

> The why is in `intent.md`; the order of work and the Proof commands are in
> `plan.md`. Decisions: `adr/`. Each scenario names the Proof command of
> `plan.md` that carries it out.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## Unit 1: rename

### §rename-folder

**EARS**: The repository shall hold the skill only as `smith-removal/SKILL.md`
and shall hold no `smith-undoable/` folder.

**GWT**:
- Given the branch after the change
- When Proof command 1 lists the two paths
- Then `smith-removal/SKILL.md` exists and `smith-undoable` does not, and
  `git diff -M --stat origin/main` shows the move as a rename

### §rename-frontmatter

**EARS**: The frontmatter of `smith-removal/SKILL.md` shall hold `name:
smith-removal` and the description recorded in
[2026-12-01-removal-description](adr/2026-12-01-removal-description.md).

**GWT**:
- Given `smith-removal/SKILL.md`
- When Proof command 3 prints its `name` and `description` lines
- Then the name is `smith-removal` and the description begins "Irreversible
  and shared-state actions. Use for anything that cannot be rebuilt"

### §no-old-name

**EARS**: No living file shall name `smith-undoable`. The folder
`docs/smith-removal/` and the ADRs merged before the change are not living
files.

**GWT**:
- Given the branch after the change
- When Proof command 2 searches the tracked files outside those paths
- Then it prints nothing

### §pointer-target

**EARS**: The pointer in `smith-guidance/SKILL.md` shall name
`@smith-removal/SKILL.md`, and the trigger table
`smith-ctx-claude/skill-triggers.json` shall name `smith-removal` for the
undoable-operation pattern.

**GWT**:
- Given the two files
- When Proof command 4 searches them
- Then each shows `smith-removal` and neither shows `smith-undoable`

### §tests-pass

**EARS**: The test runners of the touched files shall pass.

**GWT**:
- Given the branch after the change
- When Proof command 5 runs the runners
- Then each ends with no failure

## Unit 2: rules moved in

### §rule-ask-first

**EARS**: `smith-removal/SKILL.md` shall hold the rule to ask before any
destructive or hard-to-reverse action, in the wording that `smith-guidance/SKILL.md`
holds for it.

**GWT**:
- Given `smith-removal/SKILL.md` and `smith-guidance/SKILL.md`
- When Proof command 6 searches both for the sentence "Ask before any destructive or hard-to-reverse action"
- Then both files hold it

### §rule-standing-authorization

**EARS**: `smith-removal/SKILL.md` shall state that a standing authorization
covers only what the session created, with no wildcard or shared prefix, and
that shared state gets no standing authorization and is asked each time.

**GWT**:
- Given `smith-removal/SKILL.md`
- When Proof command 7 searches it for the statement
- Then it is found once, and no text of the form `Bash(` appears in the file

### §rule-no-bypass

**EARS**: `smith-removal/SKILL.md` shall state that a guard is never bypassed,
and that bypassing one is never proposed, before or after it blocks, and that
git hooks run without `--no-verify`.

**GWT**:
- Given `smith-removal/SKILL.md`
- When Proof command 8 searches it for the two statements
- Then each is found once

### §rule-fence

**EARS**: `smith-removal/SKILL.md` shall hold Chesterton's fence: state a
thing's purpose and why it no longer holds before removing it.

**GWT**:
- Given `smith-removal/SKILL.md`
- When Proof command 9 searches it for the rule
- Then it is found once, besides the description

### §rules-short

**EARS**: `smith-removal/SKILL.md` shall stay below 1,000 words, and none of
the moved rules shall add a parenthetical example list.

**GWT**:
- Given `smith-removal/SKILL.md`
- When Proof command 10 counts its words and Proof command 11 lists the
  parentheses of the added rules
- Then the count is below 1,000 and the only parenthesis is the name
  "(Chesterton's fence)", not a list of examples

## Unit 3: always loaded

### §always-loaded-line

**EARS**: The "Always loaded" line of `AGENTS.md` and the "Core (always
load)" block of the skill catalog in `smith-ctx-claude/REFERENCE.md` shall
both list `smith-removal`, and `smith-removal` shall be under no other block
of the catalog.

**GWT**:
- Given `AGENTS.md` and `smith-ctx-claude/REFERENCE.md`
- When Proof command 12 lists the entries of the "Always loaded" line and the
  entries of the "Core (always load)" block
- Then both lists hold `smith-removal` in the same order, the catalog holds one
  `<skill name="smith-removal"` line, and
  `smith-axiom-identifier/scripts/verify-anchors.sh` exits 0

### §core-row

**EARS**: The "Core" row of the skill table in `README.md` shall list
`smith-removal`, and no other row shall.

**GWT**:
- Given `README.md`
- When Proof command 13 searches it for `smith-removal`
- Then the one table row that names it is the "Core" row

### §no-copies

**EARS**: `smith-guidance/SKILL.md`, `smith-principles/SKILL.md` and
`smith-git/SKILL.md` shall not repeat the rules that `smith-removal/SKILL.md`
holds (ask first, Chesterton's fence, let git hooks run); `smith-guidance/SKILL.md`
shall point to `@smith-removal/SKILL.md` for them.

**GWT**:
- Given the three files
- When Proof command 14 searches them for the three sentences
- Then it prints nothing, and `smith-guidance/SKILL.md` holds one pointer to
  `@smith-removal/SKILL.md`
