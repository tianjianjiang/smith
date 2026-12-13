# Intent: smith-removal

Status: proposed on 2026-12-07.

## Problem

Two skill files cover one subject. `smith-undoable/SKILL.md` holds the rule
that an erase, an overwrite or a truncation is done as a move or a move to the
Trash. The related rules sit elsewhere: the erase rule is repeated in
`smith-guidance/SKILL.md`, and the pre-approval rules sit in
`smith-ctx-claude-mode-auto/SKILL.md`. Chesterton's fence, the limit on
standing authorizations and the ban on bypassing a guard are not written in
any skill that is always loaded. `smith-undoable` loads only when its
description matches, although an erase that nothing can undo is the harm
the repository most needs to prevent.

## Proposed outcome

- One skill, `smith-removal`, holds the rules about actions that cannot be
  undone and about shared state. It replaces `smith-undoable`, under one
  objective.
- `smith-removal` is always loaded.
- Every reference to `smith-undoable` names `smith-removal`.
- The rules of the other places move into `smith-removal`, and
  `smith-ctx-claude-mode-auto` is retired to `.deprecated/` with the content
  that is not a pre-approval rule kept in `smith-ctx-claude` and
  `smith-worktree`.

The change ships as four pull requests, each one unit:

1. Rename `smith-undoable` to `smith-removal`, with its description and every
   reference.
2. Move the rules into `smith-removal`.
3. Register `smith-removal` among the always-loaded skills.
4. Retire `smith-ctx-claude-mode-auto`.

## Affected users and systems

- Agents that load the skills of this repository, and the people who read
  their rules.
- `smith-undoable/SKILL.md` and its 18 other referencing files (the list is
  the output of Proof command 2 in `plan.md` at `origin/main`), among them
  `smith-guidance/SKILL.md`, `smith-ctx-claude/REFERENCE.md`,
  `smith-ctx-claude/skill-triggers.json`,
  `smith-ctx-claude/references/HOOKS.md`,
  `smith-ctx-claude/scripts/erase-guard.mjs` and `README.md`.
- `AGENTS.md` (the always-loaded list) for unit 3.

## Constraints

- `smith-removal` is always loaded, so it stays short. Its rules carry no
  list of examples in parentheses and no wording that gives a program a
  human trait.
- No erasing command is used to build or test this: a move or
  `/usr/bin/trash` only.
- The recorded description keeps its "such as" lists as recorded.
- `smith-guidance/SKILL.md` and `AGENTS.md` change under other work in
  progress; units 2 and 3 build after those changes merge.
- The repository is public: documents cite repository files only.

## Open questions

- The description said "for a guard that blocks one", while the no-bypass
  rule covers a bypass before any block. Answered on 2026-12-13 below.
- Unit 2 takes the standing-authorization, no-bypass and let-hooks-run rules
  from their recorded wording, cut to the form this skill uses: no list of
  examples in parentheses and no harness-specific syntax. The payload text
  that the record calls exact was not found; the owner may want the
  wording checked.
- The decision that places the Trash rule in `smith-removal` is met by the
  rule the skill already held from `smith-undoable`; nothing is added. If
  the decision means more than that text, the wording is open.
- Unit 3 removes the copies of the ask-first rule and of Chesterton's fence
  from `smith-guidance/SKILL.md` and `smith-principles/SKILL.md`, and the
  copy of "Let git hooks run" from `smith-git/SKILL.md`; no ruling
  says the copies go, so it is proposed there.

## Out of scope

- Reopening whether `smith-removal` is one objective: it is decided
  ([2026-11-29-merge-removal-undoable](adr/2026-11-29-merge-removal-undoable.md)).
- Changes to `smith-ctx-claude/scripts/erase-guard.mjs` other than its
  reference to the skill's new name.
- Any change to how skills trigger.

## 2026-12-07: the scratch-folder move is undoable

### Problem

`smith-removal/SKILL.md` "Limits" says that, where `/usr/bin/trash` is absent,
a file is moved into a scratch folder made with `mktemp -d`. The move prints
no destination, so nothing says where the file went, and the operating system
cleans its temporary folder later (macOS removes items not accessed for some
days; Linux at reboot or by `systemd-tmpfiles`). A move that cannot be found
and may be cleaned is not reliably undoable.

## 2026-12-08: a move into a folder that another program cleans

### Problem

Files were moved into a folder whose owning program deleted them on its own
cleanup schedule. The move was undoable only while that folder kept what was
moved into it, and nothing in `smith-removal/SKILL.md` said so.

### Proposed outcome (both sections)

- The scratch-folder bullet of "Limits" says to print the folder's path and to
  restore before the system cleans it.
- A new bullet right after the `mv -n` bullet says when a move counts as
  undoable: only while its destination keeps what was moved. Before moving
  into a folder that another program cleans by its own rules, the rules are
  read and a copy is kept outside both places until the moved data has
  survived that program's next cleanup; until then the move counts as
  irreversible and is asked first.

### Affected users and systems

Agents that load `smith-removal`, which is always loaded, and the people whose
files they move.

### Constraints

- `smith-removal` stays short (814 tokens at `origin/main`) and names no file
  of the harness (`adr/2026-12-10-rule-names-no-harness.md`).
- The text of the second bullet is fixed by the decision; it is not reworded.

### Open questions

None.

### Out of scope

- How the session-clear hook words its hint: `docs/smith-ctx-claude/scripts/on-session-clear.sh/`.
- Which folders are cleaned by which program: the rule tells the reader to read
  those rules, it lists none.

## 2026-12-13: the description covers a guard before it blocks

### Problem

The description of `smith-removal` says "for a guard that blocks one". The
no-bypass rule of the skill also covers a guard before it has blocked
anything, so a reader who has not yet met a block is not told to load the
skill.

### Proposed outcome

The phrase reads "for a guard, before or after it blocks one". Nothing else
of the description changes. The decision record
[2026-12-01-removal-description](adr/2026-12-01-removal-description.md)
states the same phrase.

### Affected users and systems

- Every agent session, because the skill is always loaded.
- `smith-ctx-claude/REFERENCE.md`, which repeats the description.

### Constraints

- The description names situations, not commands.

### Open questions

None.

### Out of scope

- Any other word of the description and any rule of the skill.
