# smith-subagents delegation interactivity and return hand-off — Spec

> The why is in `intent.md`; the order of work and the Proof commands are in
> `plan.md`. The rules are in `smith-subagents/SKILL.md`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## 2026-12-17 — Interactive steps a delegate cannot complete

### §spawning-interactive

**EARS**: "Spawning: scope and tools" shall contain a bullet telling the
main thread to state in the spawn prompt that the subagent stops and returns
naming the page or resource when the task may need the user.

**GWT**:
- Given `smith-subagents/SKILL.md`
- When Proof command 1 searches for the spawning bullet
- Then the bullet is present once

### §return-handoff

**EARS**: "Returns: findings, not actions" shall contain a bullet telling
the main thread to hand off to the user when a return names a step only
the user can complete.

**GWT**:
- Given `smith-subagents/SKILL.md`
- When Proof command 2 searches for the return bullet
- Then the bullet is present once

### §checklist-spawning

**EARS**: "Before spawning:" shall contain item 5 summarising the spawning
rule.

**GWT**:
- Given `smith-subagents/SKILL.md`
- When Proof command 3 searches for the checklist item
- Then the item is present once

### §checklist-return

**EARS**: "On return:" shall contain item 5 summarising the return rule.

**GWT**:
- Given `smith-subagents/SKILL.md`
- When Proof command 4 searches for the checklist item
- Then the item is present once

## 2026-12-21 — Review-loop pointer names only the general rule

### §review-loop-pointer

**EARS**: "Multi-Round Review Discipline" shall point at `@smith-review/SKILL.md`
§ Full automated pass "One instance per tool per round" as the rule that
owns the loop, and shall name no other skill and no effort level.

**GWT**:
- Given `smith-subagents/SKILL.md`
- When Proof commands 1 to 3 search the section
- Then the section carries the pointer once, no "Effort level" text, and no
  "smith-review-claude" text

### §review-loop-anchor

**EARS**: The pointer shall resolve: the quoted title shall exist in
`smith-review/SKILL.md`.

**GWT**:
- Given `smith-subagents/SKILL.md` and `smith-review/SKILL.md`
- When Proof command 4 searches `smith-review/SKILL.md` for the title
- Then the title is present

### §review-loop-eval

**EARS**: `evals/smith-subagents/SKILL.md/cases/` shall hold a case that
asks what the section says about review tools in iterative loops and expects
the single pointer.

**GWT**:
- Given the case file listed in `evals/smith-subagents/SKILL.md/eval.yaml`
- When Proof command 5 parses the case
- Then the case parses and is listed once
