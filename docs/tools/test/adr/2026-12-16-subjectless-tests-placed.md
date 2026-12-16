---
status: proposed
date: 2026-12-16
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: ["2026-12-06-subjectless-tests-stay"]
superseded-by: []
---

# 2026-12-16-subjectless-tests-placed — A test whose name matches no file goes where its checks belong, and only a test no placement fits stays

In the context of the fifteen tests that kept the suffix `.test.sh` in their skills because no file of the repository carries their name, facing [2026-12-06-tests-mirror-subjects](2026-12-06-tests-mirror-subjects.md), under which a test sits at the path of its subject, the decision is to move a test to the path of the file it tests, to merge it into the test of that file, to replace a test that compares approved wording by a tool with data ([2026-12-16-wording-as-data](2026-12-16-wording-as-data.md)), to erase a test that only searches a document and carry its checks as Proof commands in the plan of the document's subject, and to leave in place the tests to which no existing file gives a subject, and against naming a new subject for a check of the whole repository and against editing the tests of a file that another open change edits, to achieve that every test with a subject mirrors it and that no test only searches a document, accepting that four tests keep the suffix `.test.sh` and the runner keeps running it.

**Context.** [2026-12-06-subjectless-tests-stay](2026-12-06-subjectless-tests-stay.md) left all fifteen in place so that no name was invented. Eleven of them have a subject on reading: a library, a hook, a script, or a document whose wording is approved. Two scan the whole tree for characters or calls; no file carries their name, and each has documents under its own name. Two test `smith-ctx-claude/scripts/enforce-clear.sh`, which another open change edits.

**Decision drivers.** A test sits at its subject's mirrored path; no invented name or path; a check that only searches a document is not a test; no test is lost without its check being carried or named as no invariant; no edit of a test under an open change.

**Considered options.**

- Keep all fifteen. Pro: nothing changes. Con: eleven exceptions to a rule have a subject.
- Place each by its checks, leave the rest. Pro: every move follows an existing path; the two repository-wide checks and their documents stay intact. Con: four tests keep the suffix.
- Extract a script for each repository-wide check so that it gets a subject. Pro: no exception. Con: two new script names, and the checks stop being tests.

**Decision outcome.** Chosen option: place each by its checks and leave the rest, because it changes least and invents no name. `plan.md` "The subject-less tests, planned 2026-12-16" lists each test with its placement.

**Consequences.** The runner and the selector do not change and still run every `*.test.sh` that git lists. `erasing-calls.test.sh` and `invisible-characters.test.sh` stay. `enforce-clear-state.test.sh` and `enforce-clear-state-dispatch.test.sh` stay until the other change has merged.
