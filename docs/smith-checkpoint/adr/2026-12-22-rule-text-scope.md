---
status: accepted
date: 2026-12-22
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-22-rule-text-scope — One section states the rule, and each neighbour points or holds its own fact

In the context of the new section of `smith-checkpoint/SKILL.md`, facing a rule whose parts overlap "Checkpoint hygiene" of `smith-validation/SKILL.md` and a Basic-Memory fact (a `.txt` suffix keeps the bytes of a saved copy), the decision is to state the durable-path rule once in the checkpoint skill with three bullets (a needed file moves to a durable path in the turn it is written or cited; the body lists each path under Related with the SHA-256 of a cited source; only a file no memory needs may stay in a temp folder), to replace the move-or-record clause of "Checkpoint hygiene" by a pointer to that section while it keeps the census, the rule for a "persisted to X" claim and the known gap, and to add the suffix fact to `smith-bm/SKILL.md` with locators into Basic-Memory 1.1.0, and against a second statement of any of them, to achieve each rule in one skill, accepting that three skills change.

**Context.** `smith-validation/SKILL.md` already asks for a record or a move to a durable place for every file created outside the repository. `smith-bm/SKILL.md` holds the Basic-Memory facts and pins its locators to one commit. Another change edits the Next guidance of `smith-checkpoint/SKILL.md`.

**Decision drivers.** Nothing is said twice. The edit stays clear of the Next guidance. A Basic-Memory fact belongs in `smith-bm`.

**Considered options.**

- Rule in the checkpoint skill only, hygiene bullet and suffix fact unchanged. Con: the duty stays stated twice and the suffix fact in no skill.
- Rule and suffix fact both in `smith-checkpoint/SKILL.md`. Con: a Basic-Memory fact outside `smith-bm`.
- The chosen scope.

**Decision outcome.** Chosen option: the chosen scope, because each statement then has one home.

**Consequences.** The section name is `Files a later work thread relies on`; a rename needs two pointers changed. The suffix locators are re-checked when the documented release changes.
