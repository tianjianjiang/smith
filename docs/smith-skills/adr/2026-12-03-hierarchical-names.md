---
status: proposed
date: 2026-12-03
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-03-hierarchical-names — Skill names run from general to specific

In the context of naming smith skills, facing names with no common pattern, the decision is for `smith-«family»-«member»[-«variant»]`, general to specific, and against free-form names, to achieve families that a sorted listing shows together, accepting renames of skills that do not fit when a change touches them.

**Context.** Existing names such as `smith-ctx`, `smith-ctx-claude` and `smith-ctx-claude-mode-auto` already run from general to specific; others do not.

**Decision drivers.** A reader finds related skills by prefix.

**Considered options.**

- Free-form names.
- Names that follow the hierarchy of the subject.

**Decision outcome.** Chosen option: names that follow the hierarchy of the subject, because the prefix then states the family.

**Consequences.** A skill whose name breaks the pattern is renamed when a change touches it; slash commands change with the names.
