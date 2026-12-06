# Plan: descriptive and meaningful phrases, DAMP, over DRY in smith-tests (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-tests/SKILL.md`: one bullet in "CRITICAL".
- `docs/smith-tests/`: these documents and `adr/`.

## Order of work

One pull request, two commits:

1. `docs(smith-tests): add intent, spec, plan and ADR for test duplication rule`.
2. `docs(smith-tests): prefer descriptive and meaningful phrases`.

## Risks

- The wording is not confirmed; the ADR stays `proposed` and `intent.md`
  carries the open question.
- The rule is an exception to the DRY Check of `smith-principles/SKILL.md`,
  which this change does not edit; `intent.md` carries the open question.
- The skill is loaded on every test task; the rule is one line.
- No test compares document wording. The Proof commands below are the
  checks until a verify tool for wording exists.
- `smith-tests/SKILL.md` holds no anchors, so no hash changes.

## Proof

Run from the repository root; each command prints what follows it.

- Bullet present, on one line, with the exact wording:
  `git grep -c '^- Prefer descriptive and meaningful phrases, DAMP, over DRY in tests: duplication in a test is acceptable when it makes the test simpler and clearer$' smith-tests/SKILL.md | cut -d: -f2`
  prints `1`; it prints nothing when the bullet is absent.
- Bullet present and free of forbidden words (`§helpers-silent`,
  `§plain-wording`, `§duplication-condition`):
  `git grep -h '^- Prefer descriptive and meaningful phrases, DAMP, over DRY' smith-tests/SKILL.md | grep -c -v -i -e '(' -e 'e\.g\.' -e helper -e every -e must -e 'even when'`
  prints `1`; it prints `0` when the bullet is absent or holds a forbidden word.
- Premise check, run on `origin/main`:
  `git grep -c -i -e DAMP -e DRY -e helper origin/main -- smith-tests` exits 1
  with no output, and
  `git grep -c -i 'subject under evaluation' origin/main` exits 1 with no output.
- `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
