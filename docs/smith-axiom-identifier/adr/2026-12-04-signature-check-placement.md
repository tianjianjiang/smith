---
status: accepted
date: 2026-12-04
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-04-signature-check-placement — Check anchor signatures in preflight and in CI

In the context of verifying who signed the commits that last changed each `smith-axiom-*` skill, facing a check that a push can skip locally and that CI (continuous integration) runs only after the push, the decision is for running the signature check both in `/smith-preflight` before a push and in a CI workflow after it, shipped as one native gh stack, and against choosing one of the two places, to achieve a check both before and after every push, accepting two places to keep in step.

**Context.** `verify-anchors.sh --signatures` checks that each `smith-axiom-*` skill was last changed by a verified commit.

**Decision drivers.** A push should meet the check before it leaves the machine and again where no local step can be skipped; the preflight check should be usable before the skill it runs is merged.

**Considered options.**

- Preflight and CI, as one gh stack. Pro: a check before and after every push. Con: two places to keep in step.
- Preflight only. Pro: one place. Con: a push that skips preflight goes unchecked.
- CI only. Pro: no local step to skip. Con: a problem shows only after the push.

**Decision outcome.** Chosen option: preflight and CI, as one gh stack, because a push then meets the check before it leaves the machine and again where no local step can be skipped. The stack is a native gh stack (github/gh-stack, https://github.com/github/gh-stack), bottom to top: `feat/preflight-anchor-signatures`, the anchor-signatures check in `smith-preflight`, which reports `N/A:no-check-script` while the repository has no `verify-anchors.sh`; `feat/axiom-identifier`; `ci/verify-anchors`, the CI workflow. The bottom layer is merged first on its own, so later pushes pass the check. The preflight layer names its owner by the whole-skill locator `@smith-axiom-identifier/SKILL.md`, with no selector; the `feat/axiom-identifier` layer turns it into a pointer to the "Running the Check" anchor and adds the pointer notice line, as [2026-12-03-stop-and-ask](2026-12-03-stop-and-ask.md) requires.

**Consequences.** The check runs in two places that must change together; the stack's layers merge bottom-up.
