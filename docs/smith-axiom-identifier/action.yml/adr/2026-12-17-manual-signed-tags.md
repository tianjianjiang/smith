---
status: accepted
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-manual-signed-tags — A release is a manual signed tag on a main commit whose CI is green

In the context of releasing the action under exact version tags, facing a choice between a release workflow and a manual release, the decision is a manual release: a signed annotated tag on a commit of `main` whose CI run succeeded, with the tag message and the release notes shown to the owner before the tag is pushed, and against a release workflow and against a tag that GitHub creates with the release, to achieve a tag that carries the maintainer's signature and a release that nobody publishes unseen, accepting that each release is a few commands run by hand.

**Context.** The repository's ruleset requires signed commits on the default branch. A tag that `gh release create` makes from `--target` is created by GitHub without a signature of the maintainer. `gh release create «tag» --verify-tag` aborts when the tag is not yet on the remote. With immutable releases (see [2026-12-17-immutable-releases](../../../.github/workflows/ci.yml/adr/2026-12-17-immutable-releases.md)), a published tag cannot be moved or reused.

**Decision drivers.** A tag cannot be corrected after publication; the owner sees the tag message and the notes first; the least machinery that the repository has no evidence it needs.

**Considered options.**

- Manual: `git tag -s`, push the tag, `gh release create «tag» --verify-tag --notes-file «notes»`. Pro: a signed tag; the owner sees the payload; no new tool. Con: manual steps.
- A release workflow on a pushed tag. Pro: repeatable. Con: another workflow to pin and keep, and a workflow-created release cannot carry the maintainer's signature on the tag.
- A release tool such as release-please. Con: an extra dependency to pin, with no evidence of need for one action and few releases.

**Decision outcome.** Chosen option: manual. Before the tag, `gh run list` shows a successful CI run of the push to `main` that made the commit. The release notes hold the tag and the full commit hash, the changes since the previous tag by their effect on callers, the input and the exit statuses, what the caller must have, the `uses:` line to pin, and the command that records the pin.

**Consequences.** The notes and the tag message are payloads and are shown first. A wrong release needs a new version.
