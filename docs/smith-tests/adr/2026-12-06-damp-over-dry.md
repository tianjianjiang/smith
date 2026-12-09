---
status: accepted
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-damp-over-dry — Tests prefer descriptive and meaningful phrases (DAMP) over DRY

In the context of tests that an agent makes DRY by moving every repeated value into shared code, facing cases that cannot be read without following that code, the decision is for one rule in `smith-tests/SKILL.md` that prefers descriptive and meaningful phrases (DAMP) over DRY in tests, with each case writing its fixture and expected output in full and naming only true invariants, and against a rule in `smith-principles/SKILL.md` or a rule that widens to evaluations, to achieve tests that read as complete specifications, accepting that test values repeat across cases.

**Context.** `smith-tests/SKILL.md` gives no limit for repetition in tests, and `smith-principles/SKILL.md` applies DRY to every task. The source is [Software Engineering at Google, chapter 12, "Tests and Code Sharing: DAMP, Not DRY"](https://abseil.io/resources/swe-book/html/ch12.html), opened 2026-12-06. The repository keeps shared test helpers in `tools/test/helpers/`. Tests and evaluations are different things; the skill covers tests only.

**Decision drivers.** A test has no test of its own, so each case must be evidently correct on reading. The exception to DRY must live where tests are governed.

**Considered options.**

- No rule. Con: DRY is applied to tests by default.
- Put the exception into the DRY entry of `smith-principles/SKILL.md`. Con: that skill applies to every task, not to tests.
- Put the exception into `smith-tests/SKILL.md` only.

**Decision outcome.** Chosen option: the third. The rule is one line in "CRITICAL" and reads: "In tests prefer descriptive and meaningful phrases (DAMP) over DRY: each case writes its own fixture and expected output in full and reads as a complete specification; name only values that are true invariants of the logic under test; duplication is acceptable when it keeps each case independently understandable." It cites no source; the source stays here. `smith-principles/SKILL.md` is not changed.

**Consequences.** Test values repeated across cases are allowed by `smith-tests/SKILL.md` alone. A change to a repeated value edits each case. A rule to load the test skills before changing a test or an evaluation is not written.
