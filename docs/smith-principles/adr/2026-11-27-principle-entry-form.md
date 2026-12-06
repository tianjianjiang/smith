---
status: proposed
date: 2026-11-27
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-11-27-principle-entry-form — Every principle takes a three-part form

In the context of `smith-principles/SKILL.md`, an always-loaded skill whose principles have no common shape, facing the need for each to be checked and applied within its limits, the decision is for one form per principle (a slogan that carries the field's name, a Check, and a Not line where a source gives a limit) and against free-form clarifications, to achieve rules that a reader can carry out and a reviewer can verify, accepting that the file grows by one or two lines per principle.

**Context.** Twelve principles stand as slogans, some with a clarification of a misreading. A slogan alone gives no criterion, and a clarification gives no common place to find the limit of a principle. The form follows the entry form of the `kayaman/skills` repository (https://github.com/kayaman/skills).

**Decision drivers.** The file is always loaded, so each entry stays short. A Check can be carried out by a reader. No example list in a rule, and no anthropomorphic wording.

**Considered options.**

- A three-part form per principle: slogan, Check, Not.
- Slogans with free-form clarifications, as before. Con: no criterion, and no fixed place for a limit.
- A longer entry with examples. Con: examples in rules add tokens to an always-loaded skill.

**Decision outcome.** Chosen option: the three-part form, because it gives each principle a criterion and a limit in a fixed place. MECE gains a no-overlap check, and SINE gains a Check. A Not line is written only where a source states a limit, so Interface Segregation and Dependency Inversion carry none.

**Consequences.** Authors of a new principle supply a Check and, where a source gives one, a Not line. `smith-principles/references/SOURCES.md` holds the evidence behind each entry.
