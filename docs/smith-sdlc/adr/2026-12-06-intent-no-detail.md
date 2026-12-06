---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-intent-no-detail — Technical detail leaves intent.md for a test, an evaluation or spec.md

In the context of Stage 1 of `smith-sdlc/SKILL.md`, facing an `intent.md` that may name files, code, commands or mechanisms, the decision is a rule that `intent.md` names none of them and that evidence goes to a regression test or an evaluation and design to `spec.md`, and against sending evidence to `spec.md`, to achieve an accepted intent that fixes the problem and not the mechanism, accepting that an author must move such detail out before the intent is committed.

**Context.** The skill's artifact chain gives `spec.md` the requirements and design, and Stage 4 the tests and the evaluation suite. It gives evidence no home in Stage 1 or Stage 2.

**Decision drivers.** Agreement with the artifact chain; change least; no example list in the rule.

**Considered options.**

- Evidence and design both go to `spec.md`.
- Evidence goes to a regression test or an evaluation; design goes to `spec.md`.

**Decision outcome.** Chosen option: the second, because it adds two sentences and sends each kind of content where the skill already keeps it.

**Consequences.** Existing `intent.md` files that name mechanisms are not rewritten; they follow the rule when next changed.
