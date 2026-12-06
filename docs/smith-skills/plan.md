# Plan: atomic, hierarchical skill names (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-skills/SKILL.md`: three bullets under "Critical Rules".
- `smith-skills/scripts/tests/atomic-hierarchical-names.test.sh`: new.
- `docs/smith-skills/`: these documents.

## Order of work

1. `docs(smith-skills): add intent, spec, ADRs and plan`.
2. `docs(skills): require atomic, hierarchical skills`: the rule and its
   test, in one commit because the test checks the rule's text.

## Risks

- The test pins the rule's wording, so a rewording must change the test in
  the same commit.
- A new skill folder whose `name` differs from its folder fails the test
  at once.

## Proof

- `sh smith-skills/scripts/tests/atomic-hierarchical-names.test.sh` prints
  `PASS: atomic-hierarchical-names`.
- With a clause removed from `smith-skills/SKILL.md`, the same command
  prints a `FAIL:` line naming it and exits non-zero.
- `sh smith-skills/scripts/tests/run-all.sh` prints `ALL PASS`.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
