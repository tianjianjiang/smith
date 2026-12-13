---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: ["2026-12-07-ralph-tests-skipped"]
superseded-by: []
---

# 2026-12-08-ralph-tests-removed — The ten Ralph cases, their helper and their guard are removed from the file

In the context of `tests/smith-ctx-claude/scripts/inject-plan.sh`, facing Tests 22 to 31, which build a Ralph state file and which stay behind a guard that does not run Tests 23 to 31, the decision is to remove the ten cases, the helper `create_ralph_state`, the guard and the `SKIP` line, and against keeping them for a restore and against rewriting them to pass, to achieve a file with no case about a deprecated loop and no idle code, accepting that nothing records what a Ralph restore would have had to satisfy.

**Context.** [2026-12-07-ralph-tests-skipped](2026-12-07-ralph-tests-skipped.md) kept the cases until a product decision on restoring the Ralph hooks. That decision is taken: [2026-12-08-retire-ralph](../../../../.deprecated/adr/2026-12-08-retire-ralph.md) retires Ralph and restores nothing. Test 22 runs and passes, but it only shows that a Ralph state file changes nothing, which no longer needs showing.

**Decision drivers.** No case about a mechanism that is deprecated; no code that never runs; the cases stay in the history.

**Considered options.**

- Remove the cases, the helper, the guard and the `SKIP` line. Pro: no idle code; the history keeps them. Con: no record in the tree.
- Keep the guard for a restore. Pro: no edit. Con: the restore will not happen.
- Rewrite the cases to pass without Ralph. Con: they would test a feature that does not exist.

**Decision outcome.** Chosen option: remove them, because the restore they waited for is ruled out.

**Consequences.** `TOTAL` counts the 211 cases that run, `Results:` reads `211/211`, and the runner prints no `SKIPPED:` line for this file. The ADR it replaces is marked superseded.
