---
status: accepted
date: 2026-12-10
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-10-objective-skill-name — Member name: objective

In the context of a smith-axiom member for the definition of done and the stopping rule, facing a choice between a term for the whole plan and a term for the endpoint, the decision is for objective, after objective specification, and against plan specification, well-specified goal and a name made from "definition of done", to achieve a name from an established ontology that says what the member holds, accepting that "objective" alone is shorter than the ontology term.

**Context.** The first member, [2026-12-03-identifier-skill-name](../../smith-axiom-identifier/adr/2026-12-03-identifier-skill-name.md), took its name from the Information Artifact Ontology. This member holds the endpoint a process must reach and the rule that stops a loop at it. Searches of EBI OLS4 (https://www.ebi.ac.uk/ols4/api/search, 2026-12-10) found no ontology term for "definition of done", "acceptance criterion", "exit criterion", "success criterion", "completion criterion" or "convergence criterion".

**Decision drivers.** A term from an established ontology; as specific as the content; the family rule that every member is always loaded and upper level ([2026-12-03-axiom-family-name](../../smith-axiom-identifier/adr/2026-12-03-axiom-family-name.md)).

**Considered options.**

- objective specification, Information Artifact Ontology `IAO_0000005`, http://purl.obolibrary.org/obo/IAO_0000005 : "A directive information entity that describes an intended process endpoint". Pro: it is the endpoint of a process, which is what a definition of done is. Con: the word "specification" is dropped from the skill name.
- plan specification, `IAO_0000104`, http://purl.obolibrary.org/obo/IAO_0000104 : a directive information entity with action specifications and objective specifications as parts. Pro: established. Con: it also covers the actions, which this member does not hold.
- well-specified goal, Behaviour Change Intervention Ontology `BCIO_050796`, http://humanbehaviourchange.org/ontology/BCIO_050796 : a goal specified in enough detail to be clear when it has been achieved. Pro: close in meaning. Con: from a narrower ontology on behaviour change.
- definition of done, as the skill's own text calls it. Pro: the term already in use. Con: no ontology holds it.

**Decision outcome.** Chosen option: objective specification (`IAO_0000005`). The skill is `smith-axiom-objective`, with the family prefix of [2026-12-03-axiom-family-name](../../smith-axiom-identifier/adr/2026-12-03-axiom-family-name.md). Its first section, "Objective Specification", holds the general rules of an objective specification in the ontology's terms.

**Consequences.** The member is always loaded, so it counts against the token budget. Only general statements enter it.
