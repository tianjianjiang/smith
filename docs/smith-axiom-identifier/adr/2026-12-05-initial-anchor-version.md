---
status: accepted
date: 2026-12-05
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-05-initial-anchor-version — Anchors stay at v0.1.0 until their first merge

In the context of anchor versions on skills that are not yet merged, facing version bumps on every edit of unshipped text, the decision is for v0.1.0 on every anchor until the skill's first merge into the default branch and against v1.0.0 until that merge, to achieve versions that describe shipped changes only, accepting that pre-merge edits change only the hash.

**Context.** [2026-12-03-anchor-form](2026-12-03-anchor-form.md) gives each anchor a Semantic Versioning version whose parts say whether a pointer's claim still holds. Before an anchored skill's first merge, nothing in it has shipped.

**Decision drivers.** A version change means something to a reader of the merged skill.

**Considered options.**

- Keep every anchor at v1.0.0 until the first merge, updating only the hash (the coordinator's proposal).
- Keep every anchor at v0.1.0 until the first merge, updating only the hash.

**Decision outcome.** Chosen option: keep every anchor at v0.1.0 until the first merge, updating only the hash, because a version change then means something to a reader of the merged skill. Before an anchored skill is first merged into the default branch, every anchor carries v0.1.0 and only its hash follows edits; MAJOR, MINOR and PATCH bumps start with changes after that merge.

**Consequences.** Before the first merge, a pointer to an edited section changes only in its hash.
