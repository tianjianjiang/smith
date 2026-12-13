# Plan: correct the Basic-Memory citations (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-checkpoint/references/checkpoint-state-integrity/spec.md`: the
  rationale of §S2.
- `smith-checkpoint/references/checkpoint-state-integrity/plan.md`: the
  `read-note` entry and the risk about `--project`.
- `smith-checkpoint/scripts/tests/basic-memory-citations.test.sh`: new,
  and run by `tools/test/run.sh`.
- `docs/smith-checkpoint/`: these documents.

## Order of work

1. `docs(smith-checkpoint): add intent, spec, ADR and plan`.
2. `docs(smith-checkpoint): cite the unknown-project error correctly`: the
   two citations and the test, in one commit because the test checks them.

## Risks

- The test pins the cited names, so renaming the function in
  `smith-checkpoint/scripts/write-checkpoint.sh` changes the test.
- The four kept line numbers go stale when the documented Basic-Memory
  release changes.

## Proof

- `sh smith-checkpoint/scripts/tests/basic-memory-citations.test.sh`
  prints `PASS: basic-memory-citations`.
- Against `origin/main`'s two documents the same command prints `FAIL:`
  lines naming `project_service.py:526` and `read-note`, and exits 1.
- `sh tools/test/run.sh --all` prints `ALL PASS`.
- `basic-memory tool read-note x --project nosuch --local` on 0.22.1 prints
  `Project not found: 'nosuch'`.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-09: loop pointers

The audit rounds of `smith-checkpoint/SKILL.md` item 5 point to the
objective anchors. The plan is in
[`docs/smith-tests/plan.md`](../smith-tests/plan.md) under the same date.
