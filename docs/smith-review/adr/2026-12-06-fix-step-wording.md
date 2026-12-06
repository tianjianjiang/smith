---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-fix-step-wording — Step 4 keeps its fix rule

In the context of step 4 "Fix & iterate" of `smith-review/SKILL.md`, the decision is for keeping "apply fixes for verified findings labelled Critical or Required (step 0)" and against adding an approval rule for fixes that edit tests, to achieve no new condition, accepting that step 0 alone governs a fix that contradicts the stated goal.

**Context.** A draft rewrite of step 4 replaced "apply high-confidence fixes" with a rule that a fix editing a test or a frozen rule waits for the user's yes. At `origin/main` the phrase "high-confidence fixes" is no longer in step 4, and step 0 already sends a fix that works around or contradicts the goal to the user, Critical included.

**Decision drivers.** Change least; no rule that nobody asked for; the repository holds no text that conflicts with step 4.

**Considered options.**

- Keep step 4 as it is. Pro: no edit. Con: no explicit rule for test edits.
- Add the drafted exception for test edits. Pro: explicit. Con: a new condition beyond step 0.

**Decision outcome.** Chosen option: keep step 4 as it is, because the conflict the draft answered is gone from the text.

**Consequences.** `smith-review/SKILL.md` step 4 is unchanged by this decision.
