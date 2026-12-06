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
