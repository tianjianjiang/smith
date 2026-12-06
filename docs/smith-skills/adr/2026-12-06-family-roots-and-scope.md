---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-family-roots-and-scope — Flat folders, roots by shared knowledge, rule from now on

In the context of applying [2026-12-03-hierarchical-names](2026-12-03-hierarchical-names.md), facing the questions of folder layout, family roots and existing skills, the decision is for flat folders, a family root only when members share knowledge, and the rule applying to skills created or edited from now on, and against nested folders, a root for every family and a bulk rename, to achieve the least change that keeps every skill loadable, accepting that existing skills keep old names until touched.

**Context.** A skill's `name` must match its directory, so a name with a hierarchy needs a folder with the same name. `smith-gh-cli` and `smith-gh-pr` share no knowledge that a `smith-gh` skill would hold.

**Decision drivers.** Change least; stay reversible; keep each skill usable alone.

**Considered options.**

- Nested folders that mirror the hierarchy.
- Flat folders, a root for every family, rename all skills now.
- Flat folders, a root only when members share knowledge, rule applies from now on.

**Decision outcome.** Chosen option: the third, because it needs no move or bulk rename and a root that holds nothing would be a skill with no concern.

**Consequences.** Members point to a root instead of restating it; the test fails if `smith-gh` appears or a skill's `name` differs from its folder.
