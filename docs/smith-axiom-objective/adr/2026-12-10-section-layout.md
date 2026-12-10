---
status: accepted
date: 2026-12-10
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-10-section-layout — Two sibling sections, labelled by their ontology terms

In the context of the two sections of `smith-axiom-objective`, facing a choice of nesting and of anchor labels, the decision is for two sections of the same level labelled objective-specification and stopping-rule, and against a nested section and against a label made from "definition of done", to achieve anchors whose hashes change independently, accepting that the relation between the two is stated in words.

**Context.** The hash of an anchor covers the section up to the next heading of the same or higher level ([2026-12-03-hash-in-anchor](../../smith-axiom-identifier/adr/2026-12-03-hash-in-anchor.md)). A nested section would lie inside the hash of its parent. The labels must come from an ontology or the skill's own text.

**Decision drivers.** Each pointer breaks only when its own section changes; no invented name.

**Considered options.**

- Two sibling sections, labels `objective-specification` (`IAO_0000005`) and `stopping-rule` (`OBI_0500022`). Pro: independent hashes; both labels are ontology terms. Con: the relation is a sentence.
- A stopping rule nested under the objective specification. Pro: the heading shows closeness. Con: an edit of the stopping rule changes the hash of its parent, and no ontology holds a part-of relation between the two ([2026-12-10-stopping-rule-part](2026-12-10-stopping-rule-part.md)).
- The label `definition-of-done`. Pro: the phrase the skills use. Con: no ontology holds it, and it is a methodology word the member leaves out.

**Decision outcome.** Chosen option: two sibling sections.

**Consequences.** The stopping-rule section says that it checks the objective specification; the objective-specification section does not mention the stopping rule.
