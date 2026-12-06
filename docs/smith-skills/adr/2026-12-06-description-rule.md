---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-description-rule — A description names triggering cases, not steps or tools

In the context of the `description` rule in `smith-skills/SKILL.md`, facing descriptions that repeat the skill's name, summarize its steps and list commands, the decision is a description that says what the skill covers and then names each triggering case once, led by its defining trait, and against a leading noun phrase and example lists, to achieve precise triggering with the fewest characters, accepting that existing descriptions keep the old shape until their skill is touched.

**Context.** Agents load a skill by its `description`. The earlier rule asked for a noun phrase saying what the skill is, then every condition for use.

**Decision drivers.** Precision about triggering situations; concision; change least.

**Considered options.**

- Keep the noun-phrase-then-conditions rule.
- Reword the rule: coverage first, then each triggering case once.

**Decision outcome.** Chosen option: the second, because it changes one bullet and no skill.

**Consequences.** Authors write shorter descriptions led by the key use case. The listing-budget guidance stays valid.
