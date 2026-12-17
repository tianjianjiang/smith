---
status: superseded
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: ["2026-12-18-no-test-only-exemption"]
---

# 2026-12-06-test-only-paths — List the paths that allow NA:test-only

In the context of marking `/code-review` `NA:test-only` in the plugin-pass receipt, the decision is for listing the exact paths and name patterns that `/code-review` skips at low effort and against the open phrase "test and fixture paths such as `*.test.*`", to achieve that no diff the tool reviewed is marked `NA:test-only`, accepting that the list must follow the tool if it changes.

**Context.** The rule in `smith-review/SKILL.md` let a reader read "paths such as `*.test.*`" as any test path, so a diff of only `smith-review/scripts/tests/run-all.sh` could be marked `NA:test-only` although the tool reviews it.

**Decision drivers.** A missing signal is never a passing one; one sentence per rule; the rule states what the tool itself skips.

**Considered options.**

- List the paths and patterns the tool skips at low effort: `test/`, `spec/`, `__tests__/`, `fixtures/`, `testdata/`, `*_test.*`, `*.test.*`. Pro: exact. Con: drifts if the tool changes.
- Keep the open phrase. Pro: no edit. Con: wider than the tool, so a reviewed diff can be marked as skipped.
- Drop `NA:test-only`. Pro: no list to keep. Con: a diff that the tool skips entirely can never show evidence.

**Decision outcome.** Chosen option: list the paths and patterns, because that is the narrowest rule that still lets a skipped diff carry a reason. Whether the tool also skips a `tests/` folder is not settled; the list does not include it.

**Consequences.** A diff of only `tests/` files is not marked `NA:test-only` and needs the tool's `(none)` as its evidence. The list is rechecked against the tool when its low-effort instruction changes.
