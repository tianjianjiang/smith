# Plan: checked fixture setup in the verify-review-receipt test (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-preflight/scripts/tests/verify-review-receipt.test.sh`: fixture git
  steps end in `|| fail`.
- `docs/smith-preflight/scripts/tests/verify-review-receipt.test.sh/`: these
  documents.

## Order of work

1. `docs(smith-preflight): add intent, spec and plan for the receipt probe test`.
2. `test(smith-preflight): check the fixture git steps of the probe test`.

## Risks

- None beyond the fixture stopping earlier than before on a broken git.

## Proof

- `sh smith-preflight/scripts/tests/verify-review-receipt.test.sh` prints
  `PASS: verify-review-receipt`.
- With `git` failing on `remote add` (an existing remote of that name), the
  test prints `FAIL: verify-review-receipt: could not add the origin remote`.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
