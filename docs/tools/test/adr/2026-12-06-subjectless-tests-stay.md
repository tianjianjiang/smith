---
status: superseded
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: ["2026-12-16-subjectless-tests-placed"]
---

# 2026-12-06-subjectless-tests-stay — Tests that no file names stay in place, and the runner finds tests through git

In the context of retiring `list-folders.sh`, facing fifteen tests whose name matches no file of the repository, so that no mirrored path exists for them, the decision is to leave them at their paths with the suffix `.test.sh`, to have the runner run every file under `tests/` and every `*.test.sh` that git lists elsewhere, and to list them itself through `run.sh --list` so that the full suite does not depend on the selector, and against merging or renaming them in this change and against failing the suite on them, to achieve a green suite on every layer without a name the owner has not approved, accepting that §tooling-outside-tests holds only for the tests that have a subject.

**Context.** `list-folders.sh` lists the folders `«skill»/scripts/tests/` that hold a `*.test.sh`; a deleted test is reported only when its folder is listed. `spec.md` §names-say-what lets a name through only when it is approved.

**Decision drivers.** Every layer stays green; no new name without approval; the folder lister goes.

**Considered options.**

- Leave them, list tests through git. Pro: nothing is renamed or merged; the lister goes. Con: a rule has fifteen named exceptions.
- Merge each into a test of a related subject. Pro: no exception. Con: a merge is a change of its own and picks a name.
- Let the runner fail on them. Pro: honest. Con: the suite is red until the owner decides.

**Decision outcome.** Chosen option: leave them and list through git, because it changes least and is undone by moving them later.

**Consequences.** `plan.md` lists the fifteen. A test outside `tests/` that no one lists is still found, and a deleted test is reported with no folder list.
