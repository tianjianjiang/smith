---
status: accepted
date: 2026-12-11
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-11-three-layers — One member of general statements over a shared bar and a change's own criteria

In the context of what counts as done, facing a shared bar, a change's own criteria and a general rule that all need a home, the decision is for one member, `smith-axiom-objective`, holding only general statements in ontology terms, with `smith-dev` "Pre-PR Quality Gates" as the concrete shared bar and `smith-review` step 0 holding a change's own criteria, and against a split of the member and against methodology words in it, to achieve one general rule that every skill can point to, accepting that the three layers sit in three skills.

**Context.** The quality gates of `smith-dev` apply to every change; a change adds criteria of its own from its commit type and goal; the general rule that an objective specification is shared and extended, never weakened, applies to both. Three independent analyses compared the options on 2026-12-11.

**Decision drivers.** The family rule that members hold only general statements ([2026-12-03-axiom-family-name](../../smith-axiom-identifier/adr/2026-12-03-axiom-family-name.md)); each member counts against the always-loaded budget; terms from an established ontology.

**Considered options.**

- One member, three layers. Pro: one anchor per rule, concrete bars stay in lower skills. Con: the layers are in three places.
- Two members, one for the objective specification and one for the stopping rule. Pro: one rule each. Con: a second always-loaded skill.
- Putting the quality gates in the member. Pro: one file. Con: they are concrete and tool-bound, which the family rule excludes.

**Decision outcome.** Chosen option: one member, three layers, with the general statements worded in terms of `IAO_0000005`, `OBI_0000417` and `OBI_0500022`. `smith-guidance` carries lines that say to report done only after verification; they overlap the member and stay as they are.

**Consequences.** `smith-review` and `smith-sdlc` point to the member's anchors; `smith-dev` is unchanged.
