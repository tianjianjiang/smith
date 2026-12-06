---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-name-skipped-tests — The runner names a test that skipped and still counts it as passed

In the context of `smith-ctx-claude/scripts/tests/run.sh`, which treats a test that prints `SKIP` and exits 0 as passed, facing a skip that is visible only in the middle of the log, the decision is to print one `SKIPPED:` line per such test before `ALL PASS`, and against failing the run on a skip and against leaving the output as it is, to achieve a visible skip without a new failure, accepting that a skipped test still counts as passed.

**Context.** Tests skip when a tool is missing (`attribution-guard.test.sh`, `set-aside.test.sh`) and the live evals skip unless their switch is set. `verify-self-containedness.sh` already names a skip as `SKIPPED` and exits 0.

**Decision drivers.** The live evals must keep passing when their switch is unset; a skip must be seen; nothing that reads the output may break.

**Considered options.**

- Name the test in a `SKIPPED:` line, exit status unchanged. Pro: the form of `verify-self-containedness.sh`; no new failure. Con: a skip still passes.
- Fail the run on any skip. Pro: no silent skip. Con: every live eval fails unless run.
- Leave it. Pro: no change. Con: a test that checked nothing is reported as passed with no summary.

**Decision outcome.** Chosen option: name the test, because it makes the skip visible and fails nothing that passes today.

**Consequences.** `run.sh` output gains lines that start with `SKIPPED:`. Whether a skip should fail the run stays open (`intent.md`).
