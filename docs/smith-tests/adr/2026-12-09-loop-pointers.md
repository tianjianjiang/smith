---
status: accepted
date: 2026-12-09
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-09-loop-pointers — Loops point to the objective anchors and take the default round limit from the stopping rule

In the context of the skills that own an iterative loop (`smith-tests`, `smith-validation`, `smith-checkpoint`), the decision is for pointing each loop to the `objective-specification` and `stopping-rule` anchors of `smith-axiom-objective/SKILL.md` and for leaving the round limit to the stopping rule, whose default is stated there, and against restating a definition of done or a stopping rule in each skill or in `smith-guidance/SKILL.md`, to achieve one definition of each rule, accepting that each loop skill carries the pointer notice and depends on the member being loaded.

**Context.** Each loop skill said "iterate until" a promise holds, or ended its rounds by its own condition. The member `smith-axiom-objective` holds both rules and states that a round limit is a parameter of the loop that uses the rule and, unless the loop states another, is three. An earlier draft put a stopping rule of 12 lines into `smith-guidance/SKILL.md`.

**Decision drivers.** One definition per rule; the pointer form of `smith-axiom-identifier/SKILL.md`; `smith-guidance` is loaded on every task and stays unchanged; a loop keeps what only it knows, which is what one round is and what a round checks.

**Considered options.**

- Restate the rules in every loop skill. Pro: each skill reads alone. Con: the restatements drift from the member.
- Put one stopping rule in `smith-guidance/SKILL.md`. Pro: always loaded. Con: it grows a skill loaded on every task and adds a second definition beside the member's.
- Point each loop skill to the two anchors. Pro: one definition, no new text in `smith-guidance`. Con: a pointer and the notice line in each skill.

**Decision outcome.** Chosen option: point each loop skill to the two anchors, keeping in the skill what one round is and what a round checks; a loop states a round limit only when it differs from the default. Where a script runs a loop, its round limit is a parameter with a default; the script stops and reports non-converged at the limit, and a test proves it.

**Consequences.** `smith-guidance/SKILL.md` is unchanged. A change to either anchor changes its hash, so the pointers need the new id. No script in the repository runs a loop of fix rounds, so no script changes.
