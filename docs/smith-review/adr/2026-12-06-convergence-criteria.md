---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-convergence-criteria — Convergence has no minimum round count

In the context of step 5 of `smith-review/SKILL.md`, the decision is for keeping the stop rule (no Critical or Required finding open and a latest receipt with no applicable tool skipped) and against adding a minimum number of rounds, to achieve no extra round once the criteria hold, accepting that a first clean round can end a review.

**Context.** A report said step 5 stops on a clean round or two Info-only rounds and that another record asks for at least three rounds. At `origin/main` step 5 contains no round count and no mention of Info-only rounds.

**Decision drivers.** Change least; the criteria are canonical in step 5 and referenced from `smith-gh-pr` and `smith-ship`; extra rounds cost time.

**Considered options.**

- Keep step 5 as it is. Pro: no edit, no new condition. Con: a minimum of three rounds, if wanted, is not stated.
- Add a minimum of three rounds. Pro: more passes before convergence. Con: a new condition, and rounds after a clean one add cost.

**Decision outcome.** Chosen option: keep step 5 as it is, because its text holds no conflicting round count; the minimum remains an open question for the repository owner.

**Consequences.** `smith-review/SKILL.md` step 5 is unchanged by this decision.
