# smith-validation subagent tool name — Spec (the contract)

> The why is in `intent.md`; the order of work and the commands are in `plan.md`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §subagent-tool-name

**EARS**: `smith-validation/SKILL.md` shall name the tool that spawns a subagent `Agent` and shall not name it `Task`.

**GWT**:
- Given `smith-validation/SKILL.md`
- When it is searched for the phrase "Task tool"
- Then none is found, and the line that named the tool now says "Agent tool"

## 2026-12-09: debugging loop pointers

The "Debugging Loop" section of `smith-validation/SKILL.md` points
to the objective anchors. The spec is in
[`docs/smith-tests/spec.md`](../smith-tests/spec.md) under the same date.
