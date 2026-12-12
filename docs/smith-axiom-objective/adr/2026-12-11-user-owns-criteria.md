---
status: accepted
date: 2026-12-11
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-11-user-owns-criteria — Only the user changes a work item's own criteria; the shared bar is never weakened

In the context of a review that finds a work item short of its own criteria, facing a deferral with the user's agreement against a stopping rule that needs the objective specification met, the decision is that only the user may change a work item's own criteria and that the shared objective specification is never weakened, and against letting a deferral cover the shared bar, to achieve a loop that may still converge after the user changes the criteria, accepting that the shared bar can never be deferred.

**Context.** [2026-12-11-three-layers](2026-12-11-three-layers.md) says a work item's own criteria add to the shared bar and never replace or weaken it. Step 5 of `smith-review/SKILL.md` closes a Required finding by deferral with the user's agreement, which could leave a criterion unmet while the loop reports converged.

**Decision drivers.** The stopping rule checks the objective specification ([2026-12-10-stopping-rule-part](2026-12-10-stopping-rule-part.md)); a criterion changed by its owner is a different objective specification, not an unmet one.

**Considered options.**

- A bullet in the "Objective Specification" section: only the user may change a work item's own criteria; the shared one is never weakened; and the Required label of `smith-review` defers only the work item's own criteria. Pro: a deferral is the user changing the criteria, so the loop converges against the changed specification. Con: one more statement in the always-loaded member.
- Let any Required finding be deferred. Pro: no change. Con: the shared bar could be deferred, and a loop could converge with it unmet.
- Make step 5 test that the objective is met. Pro: explicit. Con: a second test beside the labels, with the same outcome.

**Decision outcome.** Chosen option: the first. A deferral with the user's agreement is the user changing the work item's own criteria, so the loop may still converge; the shared bar is never deferred.

**Consequences.** The Required label of `smith-review` reads "fix it, or, for its own criteria only, defer it with a reason and the user's agreement"; step 5 is unchanged.
