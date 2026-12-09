---
status: proposed
date: 2026-12-07
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-07-one-job-count — run.sh alone reads the job count, and other tools ask it with --jobs

In the context of `tools/test/run.sh` and `tools/test/verify-self-containedness.sh` each reading `SMITH_TEST_JOBS` while only the runner rejects an invalid value, facing fake repositories in `tests/tools/test/` that copy each tool by name, the decision is to read and check the value only in `run.sh` and to have the checker ask `sh run.sh --jobs`, which prints the validated count, and against a sourced helper file and against keeping two readers, to achieve one check and one message for an invalid value, accepting that `--jobs` becomes an interface that other scripts rely on.

**Context.** `run.sh` rejects a value that is not a positive whole number with `SMITH_TEST_JOBS must be a positive whole number`; the checker used its own default and passed any value to `xargs -P`.

**Decision drivers.** One place that reads the value; the same message from every tool; no change to the fake repositories that copy `run.sh`.

**Considered options.**

- `--jobs` on `run.sh`. Pro: one reader; `run.sh` is in every fake repository already. Con: a new option other tools call.
- A sourced helper in `tools/test/helpers/`. Pro: no new option. Con: each fake repository that copies a tool by name must also copy the helper, and a change to a helper runs the full suite.
- Keep two readers and copy the check. Pro: no change of interface. Con: two copies of one rule.

**Decision outcome.** Chosen option: `--jobs` on `run.sh`, because it leaves one reader and changes no fake repository.

**Consequences.** A tool that needs the job count runs `sh run.sh --jobs` and stops when it fails. `tests/tools/test/run.sh` carries the cases of the option.
