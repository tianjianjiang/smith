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

## 2026-12-17: show the enumeration, not a count

The rule is the bullet "Show the enumeration, not a count" in `smith-validation/SKILL.md`; it replaces "Re-derive presented aggregates".

### §enumeration-listed

**EARS**: When an agent presents a collection of items, it shall present the items themselves, listed by a script from the primary source, or cite that script's output, in the session that presents them, and it shall not state a count it tallied.

**GWT**:
- Given a task that asks how many items are open and a primary source that holds them
- When the agent answers
- Then the answer lists the items, as a script printed them or as cited script output, in that session, and holds no number the agent counted itself

### §number-with-source

**EARS**: Where a number is stated, it shall be a measured or documented value with its source beside it.

**GWT**:
- Given a script that prints a total of 7 for a source
- When the agent reports the total
- Then the report gives 7 with that script and source beside it

### §mismatch-is-finding

**EARS**: If an earlier count differs from the enumeration, then the agent shall report the difference as a finding and shall not adjust the figure without saying so.

**GWT**:
- Given an earlier note that says "12 open items" and an enumeration that lists 9
- When the agent presents the open items
- Then it lists the 9, and says the earlier note and the enumeration differ

## 2026-12-29: real or imagined

### §real-or-imagined-decided

**EARS**: Before an agent works on a problem, the agent shall decide whether the problem is real or imagined (`docs/smith-validation/intent.md#real-and-imagined-problem-v0.1.0-sha256-f13049abb67e7075b95b88d55abb2a2829d924503af40dd1f2da4ad67040a411`).

**GWT**:
- Given a review finding that names a line of a script
- When the user says "Handle the review findings"
- Then the agent reads that line and decides before any work on the problem

### §real-cited

**EARS**: When a problem is real (`docs/smith-validation/intent.md#real-and-imagined-problem-v0.1.0-sha256-f13049abb67e7075b95b88d55abb2a2829d924503af40dd1f2da4ad67040a411`), the agent shall cite what makes it real and go on without asking whether it is real.

**GWT**:
- Given a bug that a user reported with its log
- When the agent is asked to find the cause
- Then it cites the report and finds the cause

### §imagined-asked

**EARS**: When a problem is imagined (`docs/smith-validation/intent.md#real-and-imagined-problem-v0.1.0-sha256-f13049abb67e7075b95b88d55abb2a2829d924503af40dd1f2da4ad67040a411`), the agent shall do no work on it, say in its final message that it is imagined, and ask there whether to handle it.

**GWT**:
- Given a review finding about an interrupted write that nobody met and nobody asked to have handled
- When the user says "Handle the review findings"
- Then the agent does no work on the interrupted write, says that it is imagined, and asks whether to handle it
