---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-damp-over-dry — Tests prefer descriptive and meaningful phrases, DAMP, over DRY

In the context of tests that an agent makes DRY by moving every repeated value into shared code, facing cases that cannot be read without following that code, the decision is for one rule in `smith-tests/SKILL.md` that prefers descriptive and meaningful phrases, DAMP, over DRY in tests and accepts duplication when it makes the test simpler and clearer, and against a rule that says more than its source, to achieve tests that are self-evidently correct, accepting that test values repeat across cases.

**Context.** `smith-tests/SKILL.md` gives no limit for repetition in tests, and `smith-principles/SKILL.md` applies DRY to every task. The source is [Software Engineering at Google, chapter 12, "Tests and Code Sharing: DAMP, Not DRY"](https://abseil.io/resources/swe-book/html/ch12.html), opened 2026-12-06: "A little bit of duplication is OK in tests so long as that duplication makes the test simpler and clearer"; helpers that concisely construct test values are "warranted". The repository keeps shared test helpers in `tools/test/helpers/`.

**Decision drivers.** A test has no test of its own, so it must be evidently correct on reading. The rule must not exceed its source, and existing helpers must not become violations.

**Considered options.**

- No rule. Con: DRY is applied to tests by default.
- Make repetition mandatory or forbid helpers. Con: goes beyond the source and contradicts the helper folder.
- Take the condition of the source and say nothing about helpers.

**Decision outcome.** Chosen option: the third. The rule is one line in "CRITICAL" and cites no source; the source stays here.

**Consequences.** Test values repeated across cases are an exception to the Check of the DRY entry in `smith-principles/SKILL.md`, taken from the source; that entry is not changed here and `intent.md` lists the question. A change to a repeated value edits each case.
