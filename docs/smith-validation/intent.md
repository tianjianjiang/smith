# Intent: smith-validation names the subagent tool Agent

## Problem

The text of this skill names the tool that spawns a subagent in Claude Code by a name that the vendor's tools reference does not give it (https://code.claude.com/docs/en/tools-reference.md, retrieved 2026-12-10). A reader who looks for the tool by that name finds none.

## Proposed outcome

The text names the tool as the vendor's tools reference does.

## Affected users and systems

Agents and readers who follow this skill to start a subagent.

## Constraints

Only the tool name changes. A word that means a task list or an ordinary task stays.

## Open questions

None.

## Out of scope

Other places that name the tool, and the evaluation case prompt that holds a user's words and states no fact the skill must match.

## 2026-12-09: debugging loop pointers

The "Debugging Loop" section of `smith-validation/SKILL.md` points
to the objective anchors. The intent is in
[`docs/smith-tests/intent.md`](../smith-tests/intent.md) under the same date.
