---
status: proposed
date: 2026-12-13
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-13-per-run-scratch-folder — each run makes one scratch folder, exports TMPDIR to it and removes it only after a full pass

In the context of `tools/test/run.sh`, `tools/test/run-affected.sh` and `tests/smith-skills/scripts/behaviour-eval.sh` leaving scratch entries in the user's temporary folder, facing tests and scripts that make their own folders and files, the decision is that each of the three makes one folder for itself, exports `TMPDIR` to it, and removes it from an exit handler only when the status is 0, and otherwise keeps it and prints its path, and against removing nothing and against removing after every run, to achieve a passing run that leaves no entry and a failing run whose files stay for inspection, accepting that a kept folder stays until someone removes it.

**Context.** The runner and the tests made folders with a bare `mktemp`, which on macOS ignores `TMPDIR`, and nothing removed them.

**Decision drivers.** A passing run leaves nothing; a failing run keeps its evidence; only what the run made is removed; a stopped run is not mistaken for a pass.

**Considered options.**

- Remove after every run. Pro: nothing stays. Con: a failing run loses its evidence.
- Remove nothing and leave the clean-up to the user. Pro: no erasing code. Con: entries pile up.
- Remove after a full pass only. Pro: both aims met. Con: an exit handler per script, and exit statuses 129, 130 and 143 so a signal is not read as a pass.

**Decision outcome.** Chosen option: remove after a full pass only, because it is the only option that leaves nothing after a pass and keeps the evidence after a failure.

**Consequences.** `run-affected.sh` and `behaviour-eval.sh` get the same handler as `run.sh`; nested runs make their folders inside the folder of the run that started them. `tests/tools/test/run.sh` carries the cases of a pass, a failure and a TERM.
