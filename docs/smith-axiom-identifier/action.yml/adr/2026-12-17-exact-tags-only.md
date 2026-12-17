---
status: accepted
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-exact-tags-only — Consumers pin an exact version tag and no moving major tag exists

In the context of other repositories that pin the action by a Git ref, facing a choice between exact tags and a major tag that moves with each release, the decision is exact tags only, `v«MAJOR».«MINOR».«PATCH»`, and against a moving `v«MAJOR»` tag, to achieve a ref that always names one commit, accepting that a consumer receives a patch only by changing its pin.

**Context.** GitHub recommends keeping a major tag such as `v1` current to the latest release of that major version (manage-custom-actions, "Using tags for release management"). A consumer's `.github/workflows/actions.lock` records the commit a ref resolved to. GitHub's immutable releases lock a release's tag to one commit, so a major tag tied to a release cannot move. The README of `gh actions-lock` says a lockfile change that moves a floating ref back to an older commit is not detected, and advises pinning exact tags.

**Decision drivers.** A ref names one commit; a consumer's lockfile and the tag agree for as long as the tag exists; no step that rewrites a published tag.

**Considered options.**

- Exact tags only. Pro: one commit per ref; compatible with immutable releases and with the lockfile. Con: a patch reaches a consumer only when its pin changes, which Dependabot's `github-actions` updates do.
- Exact tags and a moving major tag. Pro: patches reach consumers without a change of their pin. Con: the ref names different commits over time; moving it needs a force push of a tag; a lockfile entry for it can go stale unnoticed.

**Decision outcome.** Chosen option: exact tags only. The consumer writes `uses: tianjianjiang/smith/smith-axiom-identifier@v«x.y.z»` and records the commit with `gh actions-lock`.

**Consequences.** A fix is a new patch tag and a new pin. No workflow or script maintains a major tag.
