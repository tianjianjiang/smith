# Plan: correct the Basic-Memory citations (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-checkpoint/references/checkpoint-state-integrity/spec.md`: the
  rationale of §S2.
- `smith-checkpoint/references/checkpoint-state-integrity/plan.md`: the
  `read-note` entry and the risk about `--project`.
- the test of the citations: new, run by `tools/test/run.sh`; replaced by
  Proof commands on 2026-12-16 (see below).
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

- the test of the citations printed `PASS: basic-memory-citations`, and
  against `origin/main`'s two documents it printed `FAIL:` lines naming
  `project_service.py:526` and `read-note`; its checks are the Proof of
  2026-12-16.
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

## 2026-12-16: the citation test becomes Proof commands

The test `basic-memory-citations` only searched two documents and one script
for names. A search of a document is not kept as a test, so its checks are
the commands below. The check that `write-checkpoint.sh` still defines the
function that the plan names stays here too: the behaviour of that
function is tested by `tests/smith-checkpoint/scripts/write-checkpoint.sh`,
and no other test names the function.

### Files that change

- the test `basic-memory-citations`, in `smith-checkpoint/scripts/tests/`: erased by `git rm` in the
  reviewable diff; no other test carries these checks.
- `docs/smith-checkpoint/`: these two sections.

### Risks

- A rename of `write_and_verify_basic_memory` in the script leaves the plan
  naming the old function until someone runs command 3.

### Proof

Run in the repository root. `DIR` is
`smith-checkpoint/references/checkpoint-state-integrity`.

1. `git grep -L 'resolve_project_identifier' -- $DIR/spec.md $DIR/plan.md`
   prints nothing.
2. `git grep -n -e 'project_service.py:526' -e 'not found in configuration' -e 'write_to_basic_memory' -- $DIR/spec.md $DIR/plan.md`
   prints nothing.
3. `git grep -n 'read-note' -- $DIR/plan.md smith-checkpoint/scripts/write-checkpoint.sh`
   prints nothing, and
   `git grep -c 'write_and_verify_basic_memory()' -- smith-checkpoint/scripts/write-checkpoint.sh`
   prints `smith-checkpoint/scripts/write-checkpoint.sh:1`.

### Definition of done

What the repository requires of every change: the quality gates of
`smith-dev`, a `smith-preflight` GO, and a converged `smith-review` with its
receipt.
