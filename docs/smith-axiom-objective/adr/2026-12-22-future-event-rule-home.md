---
status: accepted
date: 2026-12-22
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-22-future-event-rule-home — The rule on a fix that waits on a future event sits in the stopping rule

In the context of a fix that takes effect only after a later event and records no follow-up check, facing a choice of home for the rule, the decision is a bullet in the "Stopping Rule" section of `smith-axiom-objective/SKILL.md` with `smith-checkpoint/SKILL.md` pointing to it from its guidance on next steps, and against a rule restated in `smith-checkpoint`, against a new member and against `smith-guidance`, to achieve one home for when such a fix is done, accepting that the anchor of the section takes a new version.

**Context.** A session reported that leftover data would disappear when a background process runs, at a time nobody knew, and recorded no follow-up check; the user had to ask why nothing would look again. The "Stopping Rule" section of `smith-axiom-objective/SKILL.md` says when a loop is converged and what a loop does when it cannot converge. A fix that waits on a future event does not meet the criteria of its objective specification ([2026-12-10-objective-skill-name](2026-12-10-objective-skill-name.md)), so the rule about what to leave behind belongs next to them.

**Decision drivers.** One home for a rule; a pointer must reach an anchor of an always-loaded, upper-level skill ([2026-12-10-stopping-rule-part](2026-12-10-stopping-rule-part.md)); the checkpoint is where open items are recorded.

**Considered options.**

- A bullet in "Stopping Rule", and a pointer in `smith-checkpoint`. Pro: one home in an always-loaded skill; the checkpoint reads it without a copy. Con: the section is about loops and this is about a fix.
- The rule written out in `smith-checkpoint`. Pro: next to the place of the next steps. Con: a lower skill that no other skill may point to, and a second text to keep in step.
- A new member for this one rule. Pro: one rule per member. Con: a second always-loaded skill for one statement.

**Decision outcome.** Chosen option: the first. The wording is in [2026-12-23-future-event-wording](2026-12-23-future-event-wording.md).

**Consequences.** The anchor of the section changes, so every pointer to it takes the new id. `smith-checkpoint/SKILL.md` gains one pointer and no rule text.
