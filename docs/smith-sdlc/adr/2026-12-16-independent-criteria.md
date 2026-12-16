---
status: accepted
date: 2026-12-16
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-16-independent-criteria — Each criterion and requirement stands on its own and cites an anchor where it must rely on another

In the context of the success criteria of `intent.md` and the requirements of `spec.md`, facing criteria that lean on their neighbours or on a position, the decision is for a rule that each item restates a short condition, cites the anchor of another item only where it must rely on that item's definition, and has no two items citing each other, and against free references such as "below" or "the same condition", to achieve items that can be read, accepted and tested one at a time, accepting that an item repeats a short condition that a neighbour also states.

**Context.** [2026-12-11-objective-mapping](2026-12-11-objective-mapping.md) names the success criteria of `intent.md` and the EARS requirements of `spec.md` as a work item's own criteria. A reference by position breaks when items are reordered or edited.

**Decision drivers.** An item is read and tested alone. A reference that must exist is checkable: `smith-axiom-identifier/SKILL.md`, section "Anchor", says "The hash covers one heading section, so a criterion that is pointed to has its own heading". A section's hash covers the citations inside it, so two sections that cite each other cannot both carry a matching hash; a scratch check with `smith-axiom-identifier/scripts/verify-anchors.sh` on two documents citing each other exited 1 in each of five rounds of rewriting the hashes, reporting that the cited anchor was missing.

**Considered options.**

- Items stand alone, with an anchor citation where unavoidable. Pro: each item reads alone and a citation is verified. Con: a short condition is repeated.
- Items refer to each other freely by position or phrase. Pro: shorter text. Con: a reorder changes the meaning and nothing checks it.
- Items cite anchors freely, cycles included. Pro: no repetition. Con: a cycle cannot carry matching hashes.

**Decision outcome.** Chosen option: the first. `smith-sdlc/SKILL.md` carries one bullet in the section "Objective Specification in the Chain", after the bullet on a work item's own criteria: each item restates a short condition, cites another item's anchor as `«path»#«anchor id»` where it must rely on that item's definition, the cited item has its own heading, and no two items cite each other.

**Consequences.** Authors write a short condition again instead of pointing to it. The rule does not say whether a cycle through three or more items is allowed. The behaviour cases for the rule are in `evals/smith-sdlc/SKILL.md/`.
