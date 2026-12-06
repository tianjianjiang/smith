# Plan: smith-standards locator pointer (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-standards/SKILL.md`: the notice line and the locator bullet.
- `smith-standards/scripts/tests/locator-pointer.test.sh`: new, and listed
  in `smith-standards/scripts/tests/run-all.sh`.
- `docs/smith-standards/`: these documents. No ADR: the change takes no
  decision that outlives it.

## Order of work

1. `docs(smith-standards): add intent, spec and plan for the locator pointer`.
2. `docs(smith-standards): point the locator rule to the identifier skill`:
   the test, seen failing first, then the rule text, in one commit because
   the test checks the rule's text.

## Risks

- A later change of the `Locator` section changes its hash; the anchor
  check then fails until the pointer is updated (`smith-axiom-identifier/SKILL.md`,
  "Before You Finish").
- The test pins the bullet's wording, so a rewording changes the test in
  the same commit.

## Proof

- `sh smith-standards/scripts/tests/locator-pointer.test.sh` fails before
  the change, naming each unmet requirement, and prints
  `PASS: locator-pointer` after it.
- `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.
- `sh smith-standards/scripts/tests/run-all.sh` prints `ALL PASS`.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
