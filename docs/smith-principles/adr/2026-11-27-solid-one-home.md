---
status: proposed
date: 2026-11-27
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-11-27-solid-one-home — SOLID is defined only in smith-principles

In the context of two skills that both state the five SOLID principles, facing the risk that the two statements differ, the decision is for `smith-principles/SKILL.md` as the one home and for `smith-design/SKILL.md` referring to it, and against keeping a second list, to achieve one statement to maintain, accepting that a reader of `smith-design` follows a reference to read the Checks.

**Context.** `smith-design/SKILL.md` lists the five principles in "Before You Finish" in its own words, while `smith-principles/SKILL.md` defines them and gives their Checks, after [2026-11-27-principle-entry-form](2026-11-27-principle-entry-form.md).

**Decision drivers.** One representation per piece of knowledge (DRY). `smith-principles` is always loaded, so `smith-design` can rely on it.

**Considered options.**

- Keep the list in `smith-design` and make it match. Con: two places to edit for one rule.
- Replace the list with a reference to `smith-principles/SKILL.md`.

**Decision outcome.** Chosen option: the reference. It has no selector, because `smith-principles` is not a `smith-axiom-*` skill and the pointer rule of `smith-axiom-identifier/SKILL.md` allows a selector only into such a skill; a whole-skill reference is a locator and stays allowed.

**Consequences.** A change to a SOLID principle edits one file. The closing checklist of `smith-design` is not part of this decision.
