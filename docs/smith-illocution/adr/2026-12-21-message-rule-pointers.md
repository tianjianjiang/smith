---
status: proposed
date: 2026-12-21
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-21-message-rule-pointers — smith-standards and smith-slack point to smith-illocution

In the context of the widened `smith-illocution`, which loads by its `description` alone, facing the risk that an ordinary reply never triggers it, the decision is to add one line to the always-loaded `smith-standards` that points to it and to replace the two content lines of `smith-slack` by a pointer with the layout line kept, and against copying the rules into either skill, to achieve a single copy of the rules reached from every session, accepting one more section in an always-loaded skill.

**Context.** [2026-12-21-illocution-scope-widened](2026-12-21-illocution-scope-widened.md) widens the skill. `smith-standards/SKILL.md` is always loaded. `smith-slack/SKILL.md` held "Concise & fluent" and "No recap opener" for Slack drafts. A reference to a whole skill without a selector is a locator, which `smith-axiom-identifier/SKILL.md` allows.

**Decision drivers.** A single copy of each rule. The smallest always-loaded cost. The rule against a thank-you opener must survive in `smith-slack`.

**Considered options.**

- A one-line pointer in `smith-standards` and a pointer in `smith-slack`. Pro: one copy, few tokens.
- The three rules copied into `smith-standards`. Con: a larger always-loaded skill.
- No pointer in `smith-standards`. Con: depends on the `description` to trigger.

**Decision outcome.** Chosen option: the first. `smith-standards/SKILL.md` gets the section "Messages". The section "Voice & Structure" of `smith-slack/SKILL.md` gets a content line that names the skill and forbids a thank-you opener, and keeps its layout line.

**Consequences.** `smith-standards` grows by one section. The lines about quoting what a reply answers stay in `smith-slack`.
