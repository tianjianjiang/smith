---
status: accepted
date: 2026-11-29
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-11-29-removal-always-loaded — smith-removal is always loaded

In the context of the skills that load at the start of every session, facing a skill whose rules guard against loss that cannot be undone, the decision is for loading `smith-removal` always, and against loading it only when its description matches, to achieve that the rules are present before any erase or shared-state action, accepting the tokens it costs in every session.

**Context.** `smith-undoable` loaded only by its description. A missed trigger means the rule is absent at the moment of the harm.

**Decision drivers.** The harm cannot be undone; the trigger mechanism is a separate question; token cost.

**Considered options.**

- Load by description only. Pro: no fixed cost. Con: a missed trigger removes the rule.
- Always load. Pro: the rule is always present. Con: a fixed cost, so the skill stays short.

**Decision outcome.** Chosen option: always load, listed where the repository lists its always-loaded skills.

**Consequences.** `smith-removal` has a budget like the other always-loaded skills, and its rules carry no lists of examples.
