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
- `sh tools/test/run.sh --all` prints `ALL PASS`.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## Description rule (2026-12-06)

### Files that change

- `smith-skills/SKILL.md`: the first half of the `description` bullet.
- `docs/smith-skills/`: these documents and
  `adr/2026-12-06-description-rule.md`.

### Order of work

1. `docs(smith-skills): add the description rule documents`.
2. `docs(skills): tighten the description rule`: the rule text.

### Risks

- The new text and the listing-budget lines that follow it must not
  contradict; the later lines are kept as they are.
- No wording test exists; the Proof commands are the check until the
  verify tool of `docs/tools/test/plan.md` lands.

### Proof

- `grep -c "coherent, concise and precise" smith-skills/SKILL.md` prints
  `1`.
- `grep -c "starts with a noun phrase" smith-skills/SKILL.md` prints `0`.
- `grep -c "Put the key use case first" smith-skills/SKILL.md` prints `1`.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

The definition of done above applies unchanged.

## Description rule, second half (2026-12-10)

### Files that change

- `smith-skills/SKILL.md`: the `description` bullet loses the Claude Code
  reason after "Put the key use case first".
- `smith-ctx-claude/SKILL.md`: new section "Skill Listing Budget".
- `smith-ctx-claude/references/SOURCES.md`: the source and its retrieval date.
- `docs/smith-skills/`: `adr/2026-12-06-description-rule.md` set to
  `accepted`, `spec.md` and `intent.md`.

### Order of work

1. `docs(smith-skills): record the description rule second half`.
2. `docs(skills): move the listing budget fact to smith-ctx-claude`.

### Risks

- The `skill-lint.mjs` sentence stays and must stay in the bullet.
- The fact is re-checked on the official page on the day of the build.

### Proof

- `grep -c "1,536\|least-invoked" smith-skills/SKILL.md` prints `0`.
- `grep -c "Put the key use case first" smith-skills/SKILL.md` prints `1`.
- `grep -c "Skill Listing Budget" smith-ctx-claude/SKILL.md` prints `1`.
- `grep -c "retrieved 2026-12-10" smith-ctx-claude/references/SOURCES.md`
  prints `1`.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

The definition of done above applies unchanged.
