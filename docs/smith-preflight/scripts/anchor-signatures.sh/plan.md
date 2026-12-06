# Plan: cover the anchor-signatures probe grant (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-preflight/scripts/tests/anchor-signatures.test.sh`: the grant and
  probe-line assertions.
- `docs/smith-preflight/scripts/anchor-signatures.sh/`: these documents.

## Order of work

1. `docs(smith-preflight): add intent, spec and plan for the probe grant`.
2. `test(smith-preflight): assert the anchor-signatures grant`: the test
   assertions.

## Risks

- The grant assertions already hold at `origin/main`, so they guard
  against a later removal and do not change behaviour today.

## Proof

- `sh smith-preflight/scripts/tests/anchor-signatures.test.sh` prints
  `anchor-signatures: all tests pass`.
- With the grant removed from a copy of `SKILL.md`, or with the probe line
  duplicated, the test prints a `FAIL:` line naming it and exits non-zero.
- `sh smith-preflight/scripts/tests/verify-review-receipt.test.sh` still passes.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
