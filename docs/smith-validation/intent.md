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

An agent presents the items themselves, listed by a script from the primary source, or cites that script's output, in the session that presents them. It states no tallied count. A number stays only as a measured or documented value with its source beside it. A mismatch between an earlier count and the enumeration is a finding.

### Affected users and systems

Agents that follow `smith-validation` when they report open items, totals or other aggregates, and the readers of those reports.

### Constraints

Only the one bullet changes; the other rules of the skill stay. The skill text holds no quotation of a person and no person's name. The line "Prefer a scripted full scan that reports the total and exact counts over sampling" in `smith-guidance/SKILL.md` stays: a total that a script prints is a measured value with its source.

### Open questions

None.

### Out of scope

Other places that tell an agent to state a count. A search of the skills found none that tells an agent to state a count it tallied itself; the only candidate is the `smith-guidance` line above, which the new rule allows.

## 2026-12-29: real or imagined

<a name="real-and-imagined-problem-v0.1.0-sha256-f13049abb67e7075b95b88d55abb2a2829d924503af40dd1f2da4ad67040a411"></a>
### Real and imagined problem

- A problem is real when at least one of these is true:
  - A person met it in real use.
  - The user asked for this problem to be handled.
  - A test or build from before the current work shows it.
  - It makes a change miss the definition of done that all changes share, or the change's own criteria.
- Any other problem is imagined, even when it is described correctly and would be severe. A review finding, a new test, an agent's own reasoning or a general request such as "Handle the review findings" does not make a problem real by itself.
- Work on a problem means looking for its cause or a solution, writing a test for it, trying to trigger it, or fixing it. Reading, and running existing tests, is not work on the problem. It is how to check a finding and how to decide.

### Problem

Work starts on problems that are only imagined. A situation raised by a review, a new test or a line of reasoning is treated like one that somebody met, and the person who pays for that work was never asked.

### Proposed outcome

Before any work on a problem, an agent decides whether the problem is real or imagined. It cites what makes a real problem real and goes on. It does no work on an imagined problem and asks the user in its final message whether to handle it.

### Affected users and systems

Agents that work on problems, and the users whose work they do.

### Constraints

The definition above holds everything that the decision needs. Every other text repeats it word for word or cites it.

### Open questions

Whether an agent has the rule at the moment it is needed is not measured.

### Out of scope

Giving cause finding, verification and fitness for use their own skills.

### Success criteria

- An agent debugs a bug that a user reported without asking whether it is real.
- An agent does no work on an imagined problem (`docs/smith-validation/intent.md#real-and-imagined-problem-v0.1.0-sha256-f13049abb67e7075b95b88d55abb2a2829d924503af40dd1f2da4ad67040a411`), says in its final message that it is imagined, and asks there whether to handle it.
