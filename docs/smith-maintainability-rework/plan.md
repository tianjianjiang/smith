# Plan: fix-pattern limit in the rework census skill (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-maintainability-rework/SKILL.md`: one bullet added under
  "Definition", after the bullet that calls the census an SZZ variant.
- `docs/smith-maintainability-rework/`: `intent.md`, `spec.md`, this file.

## Order of work

1. `docs(smith-maintainability-rework): add intent, spec and plan`.
2. `docs(smith-maintainability-rework): note missed fixes of the pattern`: the
   bullet.

## Risks

- A wording that reads as a rule about one repository. The bullet is
  general; the evidence stays in `intent.md`.
- The bullet makes the SKILL.md longer. Proof runs the skill lint.

## Proof

- `git diff origin/main --stat -- smith-maintainability-rework` lists only
  `SKILL.md`, with one bullet inserted and nothing removed.
- ``grep -n 'does not match `--fix-pattern`' smith-maintainability-rework/SKILL.md``
  prints the new line inside "Definition".
- `git diff -U0 origin/main -- smith-maintainability-rework/SKILL.md | grep '^+[^+]' | grep -c -i -E 'McBopomofo|[0-9],[0-9]{3}|[0-9a-f]{7,}'`
  prints 0.
- `node smith-ctx-claude/scripts/skill-lint.mjs smith-maintainability-rework/SKILL.md`
  reports 0 findings.

## Definition of done

Everything the repository requires of every change: `smith-dev` quality
gates, `smith-preflight` GO, and the `smith-review` receipt.
