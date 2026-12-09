---
status: accepted
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-tests-mirror-subjects — A test sits at its subject's path under tests/ and drops the `.test` infix

In the context of moving every test to a root `tests/` tree, facing `spec.md` §names-say-what, which says a test carries its subject's name with no compound extension but not how a test of a `.mjs` file is named or where a test of a file in another skill goes, the decision is to place a test at `tests/«folder of the subject»/«subject name».sh`, or `.mjs` for a test written in JavaScript, and against keeping `.test.sh` and against a second tree per skill, to achieve a path from which the subject follows by removing `tests/` and the extension, accepting that a test and its subject share a name and differ by root and extension.

**Context.** Today a test sits in `«skill»/scripts/tests/` and ends in `.test.sh`; some tests exercise a file of another skill or a file in `lib/` or `hooks/`. The runner finds tests by the suffix `.test.sh`.

**Decision drivers.** One rule that a script can check; no second name for one subject; the runner must name any file whose subject is missing.

**Considered options.**

- Subject path under `tests/`, no `.test` infix. Pro: checkable by looking for `«folder»/«name».*`. Con: the extension carries no kind.
- Keep `.test.sh` under `tests/`. Pro: least edit. Con: contradicts §names-say-what.
- Tests beside their subject. Pro: no mirror. Con: contradicts §tooling-outside-tests.

**Decision outcome.** Chosen option: subject path under `tests/` without the infix, because it is the one reading of §names-say-what that the runner can check.

**Consequences.** Every moved test repoints the paths it builds from its own folder. A subject whose stem equals another's, such as `attribution-guard.sh` and `attribution-guard.mjs`, shares one test.
