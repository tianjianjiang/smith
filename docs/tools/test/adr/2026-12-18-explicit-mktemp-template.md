---
status: proposed
date: 2026-12-18
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-18-explicit-mktemp-template — a test or test tool makes scratch entries with a template under TMPDIR

In the context of tests and test tooling that make scratch folders and files with `mktemp`, facing macOS `mktemp` that ignores `TMPDIR` when it gets no template, the decision is that every such call names a template under `${TMPDIR:-/tmp}`, through `scratch_folder` and `scratch_file` of `tools/test/helpers/scratch.sh` or the same template written out where the helper cannot be sourced, and that `tools/test/mktemp-calls.test.sh` fails on a call without one, and against a wrapper script on `PATH` and against leaving each test to choose, to achieve that the per-run folder of [2026-12-13-per-run-scratch-folder](2026-12-13-per-run-scratch-folder.md) holds what the tests make, accepting that a new test must use the helper and that a few stand-ins stay on an allowlist.

**Context.** `man mktemp` on macOS says that without a template the folder comes from the user temporary folder of the system, not from `TMPDIR`.

**Decision drivers.** The same behaviour on macOS and Linux; a rule that a check can enforce; no change to the tests' cases.

**Considered options.**

- Explicit template through a helper, with a check. Pro: portable, enforced. Con: the helper must be sourced, and a few lines cannot.
- A `mktemp` wrapper first on `PATH`. Pro: no edit of the tests. Con: hides the rule and changes the tool the tests probe.
- Leave each test to choose. Pro: no change. Con: the run leaves entries again with the next bare call.

**Decision outcome.** Chosen option: explicit template through the helper, with the check, because only it holds on both systems and fails when a bare call returns.

**Consequences.** A new bare call fails `mktemp-calls.test.sh` until it uses the helper or joins the allowlist with a reason. The scripts a test starts, when they make entries, use the same template under `TMPDIR`.
