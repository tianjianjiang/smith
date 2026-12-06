---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-fixtures-mirror-tests — The data of a test sits under tools/test/fixtures at its test's folder

In the context of moving test data out of `«skill»/scripts/tests/fixtures/`, facing `spec.md` §tooling-outside-tests, which gives `tools/test/fixtures/«mirrored path»` without saying which path, the decision is to place the data of a test at `tools/test/fixtures/«folder of the test under tests/»/«path inside the old fixtures folder»`, and against one folder per test and against keeping the data beside the test, to achieve one rule that keeps the old relative paths, accepting that two tests of one folder share the data folder of that folder.

**Context.** `smith-gh-pr/scripts/tests/fixtures/` holds pull request bodies and `smith-ctx-claude/scripts/tests/fixtures/erase-guard/` holds inputs of one test. The four shell fixtures that the live evaluations start stay with the evaluations.

**Decision drivers.** `tests/` holds only tests; existing relative paths stay; the path is derivable.

**Considered options.**

- Folder of the test, old relative path kept. Pro: a one-line repoint per test. Con: shared folder for tests of one folder.
- One folder per test. Pro: no sharing. Con: renames every data path.
- Beside the test. Pro: no new path. Con: `tests/` would hold data.

**Decision outcome.** Chosen option: folder of the test with the old relative path, because it changes least and satisfies §tooling-outside-tests.

**Consequences.** A test reaches its data through the repository root, not through its own folder.
