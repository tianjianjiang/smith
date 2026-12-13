---
status: accepted
date: 2026-12-13
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-13-default-round-limit — The stopping rule gives a default round limit of three

In the context of the "Stopping Rule" section of `smith-axiom-objective/SKILL.md`, facing loop skills that each state a round limit or none, the decision is for a default round limit of three in the rule, which a loop replaces only by stating another, and against a limit in each loop skill and against no default, to achieve a limit for every loop with one statement of it, accepting that the section grows in meaning and its anchor takes a MINOR version.

**Context.** [2026-12-10-stopping-rule-part](2026-12-10-stopping-rule-part.md) says a round limit is a parameter of the loop that uses the rule and that a reached limit is a terminal non-converged state. A loop that says nothing about its limit then has none. `smith-checkpoint/SKILL.md` item 5 already stops its audit after three rounds.

**Decision drivers.** Every loop is bounded; one statement of the number; existing pointers still hold; the version rule of `smith-axiom-identifier/SKILL.md` "Anchor".

**Considered options.**

- Default of three in the rule, and a loop states another only when it differs. Pro: one place, and the checkpoint audit already uses three. Con: a loop that needs another number must say so.
- A limit stated in each loop skill. Pro: each skill reads alone. Con: the numbers drift apart, which the pointers were meant to avoid.
- No default. Pro: no change. Con: a loop that omits a limit never stops on its own.

**Decision outcome.** Chosen option: the first. The last bullet of the section reads "A round limit is a parameter of the loop that uses the rule; unless the loop states another, it is three". The meaning grew and existing pointers still hold, so the anchor of the section moves from v0.1.0 to v0.2.0 and every pointer to it takes the new id.

**Consequences.** `smith-review/SKILL.md` step 5 and the loop skills that point to the section carry the new id. The review loop takes the default of three rounds: a review with a Critical or Required finding still open after round three stops non-converged and goes to the user, with no change to `smith-review/SKILL.md`. The always-loaded member grows by a few words.
