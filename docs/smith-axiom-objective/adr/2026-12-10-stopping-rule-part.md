---
status: accepted
date: 2026-12-10
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-10-stopping-rule-part — The stopping rule checks the objective specification

In the context of the rule that ends a loop, facing a choice of home and of relation to the objective specification, the decision is for a section of `smith-axiom-objective` named after stopping rule that checks, at the end of each round, whether the objective specification is met, and against a member of its own, against leaving it in `smith-review` and against a part-of relation, to achieve one place for what a process must reach and when its loop stops, accepting that the member holds two rules.

**Context.** Step 5 of `smith-review/SKILL.md` states when a review loop stops. The general part holds for any loop. The Ontology for Biomedical Investigations defines a stopping rule as a rule that causes a stopping process to happen.

**Decision drivers.** A pointer must reach an anchor of an always-loaded, upper-level skill ([2026-12-03-pointer-target-rule](../../smith-axiom-identifier/adr/2026-12-03-pointer-target-rule.md)); each member counts against the budget; a relation between two terms must be one that an ontology holds.

**Considered options.**

- A section "Stopping Rule" in `smith-axiom-objective`, after stopping rule, Ontology for Biomedical Investigations `OBI_0500022`, http://purl.obolibrary.org/obo/OBI_0500022 : "a stopping rule (criterion) is_a rule which causes a stopping process to happen". The rule checks the objective specification (`IAO_0000005`) at the end of each round. Pro: the rule and the endpoint it tests sit together. Con: two rules in one member.
- The same section, saying that the stopping rule is a part of the objective specification. Pro: shows closeness. Con: no ontology holds that relation; the plan specification (`IAO_0000104`, http://purl.obolibrary.org/obo/IAO_0000104) has the objective specification (`IAO_0000005`) and the action specification (`IAO_0000007`) as parts, and `OBI_0500022` is only a subclass of rule (`IAO_0000055`), checked in EBI OLS4 on 2026-12-11.
- A member `smith-axiom-stopping-rule`. Pro: one rule per member. Con: a second always-loaded skill for four statements.
- Leave it in `smith-review`. Pro: no change. Con: a lower skill, which no pointer may reach.

**Decision outcome.** Chosen option: the first. The section says that the rule checks at the end of each round whether the objective specification is met, and that the loop is then converged; that a loop ending without it met, whatever the reason, is in a terminal non-converged state, escalated to the user and never reported as converged; and that a round limit is a parameter of the loop that uses the rule. A reached round limit therefore counts as non-converged.

**Consequences.** `smith-review` step 5 keeps the review's test of the rule and points to the section.
