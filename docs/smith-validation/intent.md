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

## 2026-12-17: show the enumeration, not a count

### Problem

The bullet "Re-derive presented aggregates" in `smith-validation/SKILL.md` lets an agent state a count or "N open items", provided it re-ran the enumeration first. A tally that a model makes is unreliable, so a stated number can be wrong even after the re-run, and a reader cannot check it without redoing the enumeration.

### Proposed outcome

An agent presents the items themselves, listed by a script from the primary source in the session that presents them, or cites that script and its output. It states no tallied count. A number stays only as a measured or documented value with its source beside it. A mismatch between an earlier count and the enumeration is a finding.

### Affected users and systems

Agents that follow `smith-validation` when they report open items, totals or other aggregates, and the readers of those reports.

### Constraints

Only the one bullet changes; the other rules of the skill stay. The skill text holds no quotation of a person and no person's name. The line "Prefer a scripted full scan that reports the total and exact counts over sampling" in `smith-guidance/SKILL.md` stays: a total that a script prints is a measured value with its source.

### Open questions

None.

### Out of scope

Other places that tell an agent to state a count. A search of the skills found none that tells an agent to state a count it tallied itself; the only candidate is the `smith-guidance` line above, which the new rule allows.
