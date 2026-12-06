# Retire smith-ctx-cursor and smith-ctx-kiro — Intent

## Problem

`smith-ctx-cursor` and `smith-ctx-kiro` still sit among the live skills at the
repository root, although smith no longer supports Cursor or Kiro. Both are
indexed in `AGENTS.md`, `README.md`, `smith-ctx/SKILL.md`,
`smith-ctx-claude/REFERENCE.md`, `smith-serena/SKILL.md` and
`smith-tools/SKILL.md`, and each has a skill-trigger eval file. A reader who
follows these pointers lands on a skill that is no longer maintained.

## Proposed outcome

- Both skills leave the live set, whole, and stay in the history and in a
  retirement folder, `.deprecated/`, at the repository root, which neither
  Claude Code nor pi loads.
- `.deprecated/README.md` has one row per retired skill, with the date, the
  reason and the replacement.
- No live text sends a reader to a retired skill.

## Affected users and systems

- Agents that load skills from the repository root: they stop seeing the two
  skills.
- Files that name the two skills, listed in `plan.md`.
- The skill-trigger eval files of the two skills, which move with them.

## Constraints

- A skill moves whole by `git mv`; no content is erased.
- Dated records stay as written: ADRs, merged documents under `docs/`, and the
  result files under `smith-ctx-claude/references/`.
- Each pointer text that is removed names only a retired skill; nothing else in
  the touched files changes.

## Open questions

- None.

## Out of scope

- `smith-ctx-claude-mode-auto`. It is also marked for retirement, but its
  pre-approval rules move into `smith-removal` and its model-safeguard fallback
  into `smith-ctx-claude`, and `smith-removal` does not exist at `origin/main`
  (`smith-undoable` is still separate). It stays where it is.
- Threshold values in `smith-ctx/SKILL.md` and `AGENTS.md`, apart from deleting
  the Cursor and Kiro rows and lines that name the retired skills.
- The Kiro and Cursor lines of `AGENTS.md` that name no retired skill (the
  "Kiro Terminal" section and the compatibility list), and the IDE settings
  paths in `smith-tools/SKILL.md`.
- The skill count in the `README.md` heading "Skills (47 total)", which was
  already stale before this change.
- Prompts in the eval files of other skills that mention Cursor or Kiro.
