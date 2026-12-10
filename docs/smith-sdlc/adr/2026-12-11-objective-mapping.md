---
status: accepted
date: 2026-12-11
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-11-objective-mapping — smith-sdlc maps the general concepts of "done" to its files

In the context of the SDLC skill and the new `smith-axiom-objective`, facing general concepts with no named place in the artifact chain, the decision is for a short mapping in `smith-sdlc/SKILL.md` that points to the anchor, and against putting the SDLC words in the member, to achieve a member free of methodology words and a skill that says where each concept lives, accepting that the "Definition of done" heading is a smith addition to the playbook's template.

**Context.** The member is worded in ontology terms ([2026-12-11-three-layers](../../smith-axiom-objective/adr/2026-12-11-three-layers.md)). The SDLC skill owns the words "definition of done" and "acceptance scenario".

**Decision drivers.** General statements in the axiom; the repository's `plan.md` files already end with a "Definition of done" section.

**Considered options.**

- A mapping section in the SDLC skill with a pointer. Pro: each skill keeps its own words. Con: one more section.
- The mapping in the member. Pro: one place. Con: methodology words in an axiom.
- No mapping. Pro: nothing to add. Con: the relation between the concepts and the files stays unsaid.

**Decision outcome.** Chosen option: the first. The shared objective specification is the `plan.md` section "Definition of done", which names its sources and does not restate them; a work item's own criteria are the success criteria of `intent.md` and the EARS requirements with their Given-When-Then acceptance scenarios in `spec.md`; `plan.md` "Proof" shows them met; an ADR records a decision and not a criterion. "Definition of done" joins the `plan.md` headings the skill lists.

**Consequences.** The playbook's template stays verbatim and a note after it names the added heading.
