---
status: accepted
date: 2026-12-13
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-13-done-and-flag-rule — The criterion that a suspect result does not show done moves into the objective skill

In the context of the sentence "Report done only after verification; flag empty results and results that contradict a stated pass condition, a control check, or an earlier measurement of the same quantity" in `smith-guidance/SKILL.md`, facing a rule about when a process is done that has two homes, the decision is to remove the sentence from `smith-guidance` and add one bullet to the "Objective Specification" section of `smith-axiom-objective/SKILL.md`, and against keeping it in `smith-guidance`, against keeping it in both and against a pointer left in `smith-guidance`, to achieve one home for the criterion of when a result shows a criterion met, accepting that the anchor of the section takes a MINOR version and every pointer takes the new id.

**Context.** [2026-12-11-three-layers](2026-12-11-three-layers.md) left the lines of `smith-guidance` that say to report done only after verification where they were, because they overlap the member. The section "Objective Specification" already says that a process is done only when the criteria its objective specification states are met at its end. The empty or contradicting result is a case of a criterion not shown met.

**Decision drivers.** One home for a rule; both skills are always loaded, so a reader of one has the other; the version rule of `smith-axiom-identifier/SKILL.md` "Anchor"; the member keeps general wording (OB-5 of `docs/smith-axiom-objective/spec.md`).

**Considered options.**

- Move the sentence into the section, reworded as a criterion, and leave nothing in `smith-guidance`. Pro: one home next to the rule it qualifies; no pointer needed because the member is always loaded. Con: the anchor takes a new version and six pointers change.
- Keep it in `smith-guidance`. Pro: no change. Con: the criterion is stated away from the rule about when a process is done.
- Keep it in both. Pro: each reader sees it. Con: two texts that drift apart.

**Decision outcome.** Chosen option: the first. The bullet follows the one on when a process is done and reads "An empty result, or a result that contradicts a stated pass condition, a control check or an earlier measurement of the same quantity, does not show a criterion met; flag it". The meaning grew and existing pointers still hold, so the anchor moves from v0.1.0 to v0.2.0 and every pointer to it takes the new id.

**Consequences.** `smith-guidance/SKILL.md` loses one bullet and stays over its 2,000-token budget; `smith-axiom-objective/SKILL.md` grows by a few tokens and stays under it. The pointers of `smith-checkpoint`, `smith-review`, `smith-sdlc`, `smith-skills`, `smith-tests` and `smith-validation` carry the new id, and so do the searches in `docs/smith-tests/`.
