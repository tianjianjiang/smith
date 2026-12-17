---
status: proposed
date: 2026-12-18
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: ["2026-12-06-test-only-paths"]
superseded-by: []
---

# 2026-12-18-no-test-only-exemption — Give `/code-review` no test-only exemption

In the context of the `/code-review` entry of the review receipt in `smith-review-claude/SKILL.md`, the decision is for dropping `NA:test-only` and its list of paths and name patterns, and against keeping the list of [2026-12-06-test-only-paths](2026-12-06-test-only-paths.md), to achieve that no rule rests on a skip list that no source backs, accepting that a diff of only test files needs the tool's `(none)` as its evidence.

**Context.** The list (`test/`, `spec/`, `__tests__/`, `fixtures/`, `testdata/`, `*_test.*`, `*.test.*`) was taken from the tool's own low-effort instruction as read when the rule was written. The official pages list no paths that `/code-review` skips in a diff: https://code.claude.com/docs/en/code-review-local and https://code.claude.com/docs/en/code-review-customize, retrieved 2026-12-18. The only test-path list on them concerns instruction files: "If a `REVIEW.md` is in or below a subdirectory named in this list, Code Review skips it. … Tests: `test`, `tests`, `__tests__`, `testdata`, `fixtures`, `__fixtures__`, `golden`, `corpus`, `snapshots`, `__snapshots__`".

**Decision drivers.** A missing signal is never a passing one; a rule a source does not back is not kept.

**Considered options.**

- Drop `NA:test-only`. Pro: no list to keep, nothing unbacked. Con: a diff the tool skips would show no evidence.
- Keep the list of 2026-12-06-test-only-paths. Pro: no edit. Con: no source backs it.

**Decision outcome.** Chosen option: drop it, because the official pages give no basis for the list.

**Consequences.** `(none)` is the completion evidence of `/code-review` for every diff.
