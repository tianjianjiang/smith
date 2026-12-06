---
status: accepted
date: 2026-12-02
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-02-atomic-skills — Each skill is atomic and usable alone

In the context of authoring smith skills, facing skills that bundle several concerns or depend on a peer to work, the decision is for one concern that one role asks to change, one trigger in the description and use when invoked alone, and against a skill with a second independent trigger, to achieve skills that load only for the reader who needs them, accepting more and smaller skills.

**Context.** A skill loads by its `description`. A skill with two triggers loads for a reader who wants only one, and a skill that needs a peer cannot be used alone.

**Decision drivers.** Atomic and independent both hold; neither replaces the other.

**Considered options.**

- Allow a skill several triggers and rely on its sections.
- Keep one concern per skill, usable alone.

**Decision outcome.** Chosen option: one concern per skill, usable alone, because a trigger then loads exactly what the reader asked for. A second "Use when" that a reader could want without the first means a second skill.

**Consequences.** Skills split when they gain a second trigger; the test in `smith-skills/scripts/tests/atomic-hierarchical-names.test.sh` fails when the rule's text is removed.
