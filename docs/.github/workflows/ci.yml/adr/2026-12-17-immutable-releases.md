---
status: proposed
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-immutable-releases — Releases of the repository are immutable

In the context of tags that other repositories pin and record by commit in their lockfiles, facing tags that can be moved or deleted today, the decision is to enable immutable releases on the repository before the first release, and against leaving tags movable, to achieve that a published tag names one commit for as long as the release exists and cannot be reused after it is deleted, accepting that a wrong release is replaced by a new version and not corrected.

**Context.** `gh api repos/tianjianjiang/smith/immutable-releases` answers `{"enabled":false}`. GitHub's page on immutable releases says that once an immutable release is published, its tag cannot be moved, cannot be deleted while the release exists, and cannot be reused after the release is deleted; the title and notes can still be edited. A release made while the setting is off is not immutable, so the setting precedes the first release.

**Decision drivers.** A consumer's lockfile records a commit that must stay the one its tag names; the setting is one call and can be switched off.

**Considered options.**

- Enable immutable releases. Pro: protects every release tag; one call. Con: no correction of a published tag.
- A tag ruleset that blocks updates and deletions of `v*` tags. Pro: protects tags without releases. Con: a second mechanism that does what the first does for releases.

**Decision outcome.** Chosen option: immutable releases, enabled before the first release.

**Consequences.** The tag message and the release notes are shown to the owner before the tag is pushed.
