---
status: proposed
date: 2026-12-18
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-18-full-run-is-evidence — only a `--all` run writes the record, whatever its result

In the context of `/smith-preflight` checking that the full tests ran locally, facing explicit-list and changed-tests runs that also print `ALL PASS`, the decision is that only `sh tools/test/run.sh --all` (also when `run-affected.sh` falls back to it) writes the record, after the run and with either result, and that `--list`, `--jobs`, an explicit list and the changed-tests run write none, and against recording every run and against writing only a pass, to achieve a record that always means a full run and in which a later failure replaces an older pass, accepting that the changed-tests run alone never satisfies the check.

**Context.** The probe holds no test-selection rule, so the record must already mean "the full suite".

**Decision drivers.** One meaning per record; an old pass must not stand for a newer tree; no selection rule in the probe.

**Considered options.**

- Write for `--all` only, with both results. Pro: unambiguous; a failure is visible. Con: a partial run leaves no trace.
- Write for every run with a `scope` field. Pro: complete history. Con: the probe must then judge what scope is enough, which is a selection rule.
- Write only a pass. Pro: smaller. Con: a failed run on a new tree leaves an old pass in place.

**Decision outcome.** Chosen option: `--all` only, with both results, because the record then needs no judgement in the probe.

**Consequences.** The record states what happened (result, skipped tests, platform, times); the probe reads it and judges nothing about skips. A CI run writes only inside the CI checkout.
