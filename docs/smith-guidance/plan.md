# Plan: smith-guidance locator pointer (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-guidance/SKILL.md`: the notice line and the first bullet of
  "Communication Standards".
- `smith-guidance/scripts/tests/locator-pointer.test.sh`: new.
- `docs/smith-guidance/`: these documents. No ADR: the change takes no
  decision that outlives it.

## Order of work

1. `docs(smith-guidance): add intent, spec and plan for the locator pointer`.
2. `docs(smith-guidance): point the locator rule to the identifier skill`:
   the test, seen failing first, then the rule text, in one commit because
   the test checks the rule's text.

## Risks

- A later change of the `Locator` section changes its hash; the anchor
  check then fails until the pointer is updated (`smith-axiom-identifier/SKILL.md`,
  "Before You Finish").
- The test pins the bullet's wording, so a rewording changes the test in
  the same commit.

## Proof

- `sh smith-guidance/scripts/tests/locator-pointer.test.sh` fails before
  the change, naming each unmet requirement, and prints
  `PASS: locator-pointer` after it.
- `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.
- `sh smith-ctx-claude/scripts/tests/run.sh smith-guidance/scripts/tests`
  prints a pass for the test.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-07: anti-sycophancy unit

### Files that change

- `smith-guidance/SKILL.md`: the section "Anti-Sycophancy".
- `docs/smith-guidance/`: these documents. No ADR: the unit is a decision
  the owner already took.

### Order of work

1. `docs(smith-guidance): add intent, spec and plan for one sycophancy unit`.
2. `docs(smith-guidance): replace anti-sycophancy lines with one unit`.

### Risks

- A skill that names a deleted line would dangle; Proof command 3 searches
  for them.
- No test pins the wording; the Proof commands are run by hand.

### Proof

Run in the repository root.

1. `git grep -n -A6 '^## Anti-Sycophancy' -- smith-guidance/SKILL.md`
   prints the heading and the three rules;
   `git grep -n -E 'Raise concerns unprompted|Great idea|restate its strongest|Keep a well-evidenced|Check your own findings|To disagree|Challenge assumptions' -- smith-guidance/SKILL.md`
   prints nothing.
2. `git grep -n -c '^## Anti-Sycophancy' -- smith-guidance/SKILL.md`
   prints `smith-guidance/SKILL.md:1`.
3. `git grep -n -E 'Raise concerns unprompted|Great idea' -- . ':!docs'`
   prints nothing.
4. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0 and
   `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
   prints `anchor-signatures PASS`.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
