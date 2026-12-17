---
status: accepted
date: 2026-12-16
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-16-wording-as-data — The approved wording of smith-gh-pr is data that `verify-wording.sh` checks

In the context of two tests of `smith-gh-pr` that compare the text of `smith-gh-pr/SKILL.md` and `smith-gh-pr/references/REVIEW-WORKFLOW.md` with approved wording, facing the rule that a test which only searches a document is not kept, the decision is to hold the approved wording as data in `smith-gh-pr/scripts/approved-wording.txt` and to check it with `smith-gh-pr/scripts/verify-wording.sh`, which has its own test at `tests/smith-gh-pr/scripts/verify-wording.sh`, and against keeping the two wording tests and against Proof commands alone, to achieve one tool and one data file that a change of the wording edits together with the document, accepting that a reword changes the data in the same commit.

**Context.** `media-and-reading.test.sh` and `review-scope-alignment.test.sh` ran no code of the repository. Each held the approved phrases in its own awk and `grep` calls. The verb `verify` is the one of `verify-anchors.sh` and `verify-stack-scope.sh`, and the folder is the one whose documents the text describes.

**Decision drivers.** The wording is approved text that must hold on every change, so a command run by hand is too weak; one place for the text; a tool is tested like any script.

**Considered options.**

- Keep the two tests. Pro: nothing moves. Con: they test no code, and each repeats the extraction logic.
- Proof commands in the plan. Pro: no tool. Con: nothing fails when the wording drifts.
- Data plus one tool. Pro: the wording sits in one file and a plain test shows the tool fails on each kind of drift. Con: a data format to maintain.

**Decision outcome.** Chosen option: data plus one tool, because the approved wording stays enforced and the extraction exists once.

**Consequences.** `tests/smith-gh-pr/scripts/verify-wording.sh` runs the tool on the repository and on planted documents. `tools/test/hidden-reads.json` names the three documents the tool reads, so a change to one of them selects the test.
