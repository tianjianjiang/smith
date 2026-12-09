# Intent: smith-design refers to smith-principles for SOLID

## Problem

`smith-design/SKILL.md` lists the five SOLID principles in its own words
in "Before You Finish", and `smith-principles/SKILL.md` defines the same
principles with a Check each. Two statements of one rule can differ, so
SOLID has two homes.

## Proposed outcome

- "Before You Finish" of `smith-design/SKILL.md` refers to
  `smith-principles/SKILL.md` for the SOLID principles and no longer
  lists them.
- The reference has no selector, because `smith-principles` is not a
  `smith-axiom-*` skill and a pointer into it is not allowed
  (`smith-axiom-identifier/SKILL.md`, "Pointer").

## Affected users and systems

- Agent sessions that load `smith-design` when designing or reviewing
  architecture; `smith-principles` is always loaded, so the Checks are
  at hand.

## Constraints

- Only the SOLID list changes. The plugin integration section moves in
  its own change.
- This is the second pull request of the stack; the first gives the
  principles their Checks (`docs/smith-principles/`). The decision is
  recorded in `docs/smith-principles/adr/2026-11-27-solid-one-home.md`.

## Open questions

- Confirm the adopted wording; see `docs/smith-principles/intent.md`.

## Out of scope

- The Claude Code plugin integration section of `smith-design/SKILL.md`.
- The "Scope" and "Prerequisites" lines, which already name
  `smith-principles`.

## 2026-12-10: the subagent tool is named Agent

### Problem

The text of this skill names the tool that spawns a subagent in Claude Code by a name that the vendor's tools reference does not give it (https://code.claude.com/docs/en/tools-reference.md, retrieved 2026-12-10). A reader who looks for the tool by that name finds none.

### Proposed outcome

The text names the tool as the vendor's tools reference does.

### Affected users and systems

Agents and readers who follow this skill to start a subagent.

### Constraints

Only the tool name changes. A word that means a task list or an ordinary task stays.

### Open questions

None.

### Out of scope

Other places that name the tool, and the evaluation case prompt that holds a user's words and states no fact the skill must match.
