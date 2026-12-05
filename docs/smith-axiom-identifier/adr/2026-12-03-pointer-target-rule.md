---
status: accepted
date: 2026-12-03
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-03-pointer-target-rule — Pointers cite anchors of always-loaded, upper-level skills

In the context of one skill pointing to another, facing pointers by heading text, step or line number that break silently, the decision is for pointers that cite only anchors of skills that are always loaded and upper level and against anchors in any upper-level skill, to achieve targets that are always in context and never below the pointing skill, accepting that every anchored definition costs always-loaded tokens.

**Context.** Pointers by heading text, step or line number break silently when their target changes.

**Decision drivers.** A pointer's target is always in context and never below the skill that points.

**Considered options.**

- Anchors only in `smith-axiom-*` skills. Pro: a check can enforce it by path. Con: every anchored definition costs always-loaded tokens.
- Anchors in any upper-level skill. Pro: fewer always-loaded tokens. Con: the target may not be loaded.

**Decision outcome.** Chosen option: anchors only in `smith-axiom-*` skills, because a pointer's target is then always in context and never below the skill that points. A pointer is `@«skill»/SKILL.md#«anchor id»` and cites an anchor of a `smith-axiom-*` skill, the family of [2026-12-03-axiom-family-name](2026-12-03-axiom-family-name.md); never a position, a peer or a lower skill. Upper level means the ontology's upper classes, such as version control above git, not a family root named after a tool.

**Consequences.** Existing positional and heading-text pointers are to be rewritten or removed.
