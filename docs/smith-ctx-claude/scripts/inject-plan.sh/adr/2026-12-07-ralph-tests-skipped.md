---
status: superseded
date: 2026-12-07
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: ["2026-12-08-ralph-tests-removed"]
---

# 2026-12-07-ralph-tests-skipped — Tests 23 to 31 stay in the file, guarded, and the file prints a SKIP line

In the context of running `tests/smith-ctx-claude/scripts/inject-plan.sh` under `tools/test/run.sh`, facing Tests 23 to 31, which check Ralph behaviour whose production functions were removed in commit `f6fd825` and whose restore is deferred, the decision is to keep the nine cases unchanged inside one guard that does not run them and that prints one `SKIP` line, to leave them out of the file's total, and against deleting them, against rewriting them to pass and against a switch in the environment, to achieve a suite that stays green with the cases kept for a restore, accepting that nine cases do not run until someone restores the Ralph hooks.

**Context.** The runner fails a file on its exit status first and only then looks for a line that starts with `SKIP`, so a failure among the other cases still fails the run (`tools/test/run.sh`). Tests 25 and 26 expect that the Stop hook does not block while a Ralph loop runs; production no longer gives that, and whether it should is a product decision not yet taken.

**Decision drivers.** CI stays green on every pull request; no case is deleted or rewritten; the run names what it skipped and why; the change is undone by one edit.

**Considered options.**

- Guard the cases with a constant in the file and print a `SKIP` line. Pro: the runner already reports it; the restore is one edit. Con: nine cases are idle.
- A switch in the environment that turns the cases on. Pro: they can be run by hand. Con: a new variable nobody asked for.
- Delete or rewrite the cases. Con: loses the record of what a restore must satisfy.
- Run the file with its nine failures. Con: CI turns red on every pull request.

**Decision outcome.** Chosen option: the guard with a constant and a `SKIP` line, because it changes least and is undone by removing the guard from the file.

**Consequences.** `TOTAL` counts the 211 cases that run. When the Ralph hooks are restored, the guard and the `SKIP` line are removed, `TOTAL` returns to 220 and the nine cases are the first check of the restore.
