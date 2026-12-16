---
status: accepted
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-semver-first-tag — Versions follow Semantic Versioning, the first tag is v0.1.0

In the context of versioning the action by repository tags, facing the need to say what a caller can rely on, the decision is Semantic Versioning 2.0.0 with the tag `v«MAJOR».«MINOR».«PATCH»`, with a MAJOR change defined as one after which a caller's passing workflow can fail, and the first tag `v0.1.0`, and against a first tag `v1.0.0`, to achieve a version number that tells a caller whether a bump can break it, accepting that a `0.y.z` version promises less than `1.0.0`.

**Context.** The action's interface is its input `root`, its exit statuses and messages as the script's `--help` text defines them, and what it requires of the caller: a git checkout, `bash`, `sh`, `git` and a SHA-256 tool. The anchors of smith-axiom skills already carry Semantic Versions that start at 0.1.0 ([2026-12-05-initial-anchor-version](../../adr/2026-12-05-initial-anchor-version.md)). GitHub advises a new major version for changes that break existing workflows, such as changing an action's inputs.

**Decision drivers.** One rule a maintainer applies without judgement about intent; the precedent of the anchor version; a number that does not promise more than the action has shown.

**Considered options.**

- Semantic Versioning, first tag `v0.1.0`. Pro: consistent with the anchor version; under Semantic Versioning, `0.y.z` allows change. Con: a consumer may read `0.x` as unstable.
- Semantic Versioning, first tag `v1.0.0`. Pro: signals a stable interface. Con: promises compatibility before any consumer has used the action.

**Decision outcome.** Chosen option: `v0.1.0`. A change is MAJOR when a workflow that passed before, with its files unchanged, can fail or stop running after it: an input removed, renamed or with another default or meaning; an exit status with another meaning; a new tool required of the caller; or a check added to `verify-anchors.sh` that fails a repository which passed before. A change is MINOR when it adds an optional input or a behaviour that passes every repository that passed before, and PATCH when it fixes a defect and changes no interface.

**Consequences.** A change to `verify-anchors.sh` is judged by the rule above, as the action runs the script of its own commit.
