---
status: accepted
date: 2026-12-09
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-09-docs-mirror-tools-test — The documents of the test tooling sit in docs/tools/test, at the path of their subject

In the context of test tooling documents kept in `docs/test-tooling/`, a folder that mirrors no path of the repository, facing the rule that the documents of a subject sit at the subject's mirrored path under `docs/`, the decision is to move them to `docs/tools/test/` and the documents of the selector to `docs/tools/test/select.mjs/`, and against keeping `docs/test-tooling/` as a subsystem folder, to achieve a documents path that follows from the subject's path, accepting that every reference to the old folder changes.

**Context.** [2026-11-23-tools-and-tests-trees](2026-11-23-tools-and-tests-trees.md) puts the tooling in `tools/test/` and says documents about repository-wide subsystems live under `docs/` apart from the tooling. The folders of other subjects, such as `docs/smith-ctx-claude/scripts/inject-plan.sh/`, mirror the subject's path, and a file subject gets a folder named after the file. The decision log `design.md` held two decisions in one file.

**Decision drivers.** One rule from subject path to documents path; one decision per file; no reference left to a folder that mirrors nothing.

**Considered options.**

- Keep `docs/test-tooling/`. Pro: no change. Con: the path does not follow from `tools/test/`.
- Mirror the subject strictly: `docs/tools/test/` for the folder, `docs/tools/test/select.mjs/` for the selector. Pro: the path follows from the subject. Con: every reference changes.

**Decision outcome.** Chosen option: the strict mirror. The former layout documents become `docs/tools/test/intent.md`, `spec.md`, `plan.md` and `adr/`; the former `path-selection/` becomes `docs/tools/test/select.mjs/`; the record `2026-12-07-one-job-count`, whose subject is two files of `tools/test/`, joins `docs/tools/test/adr/`; the two decisions of `design.md` become records in `docs/tools/test/adr/`.

**Consequences.** `docs/test-tooling/` no longer exists. Documents that named it name the new path, except dated history lines and commit-pinned links.
