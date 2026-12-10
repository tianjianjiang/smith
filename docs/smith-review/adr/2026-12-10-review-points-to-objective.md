---
status: accepted
date: 2026-12-10
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-10-review-points-to-objective — smith-review points to the objective anchors and keeps its review parts

In the context of steps 0 and 5 of `smith-review/SKILL.md`, facing a general objective specification and a general stopping rule that now have anchors, the decision is for pointers to the two anchors, for step 0 to state the change's own criteria as an addition to the shared definition of done, for the Required label to name both, and for step 5 to keep Critical or Required as the review's test of the stopping rule, and against moving them to the member, to achieve one definition of each general rule with no change to the step numbers that other skills cite, accepting that step 0 and step 5 repeat that a change has criteria and that a review has a test.

**Context.** [2026-12-06-convergence-criteria](2026-12-06-convergence-criteria.md) records that the criteria are canonical in step 5 and referenced from `smith-gh-pr` and `smith-ship`, which also cite step 0 for the severity labels. The layers are in `docs/smith-axiom-objective/adr/2026-12-11-three-layers.md`.

**Decision drivers.** Change least; keep the steps that other skills cite; the pointer rule of `smith-axiom-identifier`.

**Considered options.**

- Pointers in both steps; step 0 states the change's own criteria ("the checkable conditions that its commit type and stated goal require"), which add to the shared definition of done, and the Required label names the shared definition of done or those criteria; step 5 keeps its Critical or Required test and the receipt criterion. Pro: both steps stay where they are. Con: a pointer line in each.
- Move the change's own criteria and the test into the member. Pro: shorter steps. Con: they speak of commit types, findings and labels, which are review words.
- Remove steps 0 and 5. Pro: the shortest file. Con: the labels, the receipt criterion and who closes a finding are review-specific and would be lost.

**Decision outcome.** Chosen option: the first. In `smith-review` "definition of done" names only the shared bar; the change's own criteria are named as such. Kept in `smith-review`: the labels Critical, Required, Optional, Nit and FYI; labelling by the main thread; the check of a fix against the goal; the receipt criterion; who marks a finding closed and how; the closed-finding rule; the settling of contradicting verdicts and the flip-flop; the in-band report. The file carries the pointer notice once, above its first pointer.

**Consequences.** `smith-review/SKILL.md` grows by the length of the two pointers, each with a 64-character hash.
