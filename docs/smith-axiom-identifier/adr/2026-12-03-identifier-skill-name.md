---
status: accepted
date: 2026-12-03
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-03-identifier-skill-name — Skill name: identifier

In the context of the first smith-axiom member, facing a generic name such as information content entity, the decision is for identifier and against document part, cross-reference, citation and reference, to achieve a name that says what an anchor is, accepting that the skill also owns locators and pointers.

**Context.** The first member defines how one text refers to another. It needs a more specific name from an established ontology than information content entity (`IAO_0000030`).

**Decision drivers.** A term from an established ontology, as specific as the skill's content.

**Considered options.**

- identifier, Information Artifact Ontology `IAO_0020000`, http://purl.obolibrary.org/obo/IAO_0020000 : "An information content entity that is the outcome of a dubbing process and is used to refer to one instance of entity shared by a group of people to refer to that individual entity." Pro: names exactly what an anchor is. Con: broader than anchors alone.
- document part (`IAO_0000314`), Cross-Reference (`NCIT_C43621`), citation (`IAO_0000301`) or reference (`SIO_000176`). Pro: established terms. Con: each names one side of the relation only.

**Decision outcome.** Chosen option: identifier (`IAO_0020000`), because it is a term from an established ontology as specific as the skill's content. The skill is `smith-axiom-identifier`, citing [2026-12-03-axiom-family-name](2026-12-03-axiom-family-name.md) for the family prefix.

**Consequences.** The skill owns every kind of reference: locators, anchors and pointers.
