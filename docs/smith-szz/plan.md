# Plan: fix-pattern limit in the rework census skill (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-szz/SKILL.md`: one bullet added under
  "Definition", after the bullet that calls the census an SZZ variant.
- `docs/smith-szz/`: `intent.md`, `spec.md`, this file.

## Order of work

1. `docs(smith-maintainability-rework): add intent, spec and plan`.
2. `docs(smith-maintainability-rework): note missed fixes of the pattern`: the
   bullet.

## Risks

- A wording that reads as a rule about one repository. The bullet is
  general; the evidence stays in `intent.md`.
- The bullet makes the SKILL.md longer. Proof runs the skill lint.

## Proof

- `git diff origin/main --stat -- smith-szz` lists only
  `SKILL.md`, with one bullet inserted and nothing removed.
- ``grep -n 'does not match `--fix-pattern`' smith-szz/SKILL.md``
  prints the new line inside "Definition".
- `git diff -U0 origin/main -- smith-szz/SKILL.md | grep '^+[^+]' | grep -c -i -E 'McBopomofo|[0-9],[0-9]{3}|[0-9a-f]{7,}'`
  prints 0.
- `node smith-ctx-claude/scripts/skill-lint.mjs smith-szz/SKILL.md`
  reports 0 findings.

## Definition of done

Everything the repository requires of every change: `smith-dev` quality
gates, `smith-preflight` GO, and the `smith-review` receipt.

# Plan (2026-12-08): rename to smith-szz (from intent.md)

## Files that change

- Moved with `git mv`: `smith-maintainability-rework/` to `smith-szz/`,
  `tests/smith-maintainability-rework/` to `tests/smith-szz/`,
  `docs/smith-maintainability-rework/` to `docs/smith-szz/`.
- `smith-szz/SKILL.md`: `name`; one Critical Rule and one Related bullet no
  longer call the skill a member; the run command names the new folder.
- `smith-maintainability/SKILL.md`: description loses "its members so far
  measure rework"; the "Members" section is removed; the census is listed
  under "Related".
- `README.md`, `smith-ctx-claude/REFERENCE.md` (3 places),
  `smith-ctx-claude/skill-triggers.json`,
  `smith-ctx-claude/scripts/tests/erasing-calls.allowlist` (the line names
  the moved test), `smith-sdlc/SKILL.md`, `docs/test-tooling/layout/plan.md`,
  `tests/smith-szz/scripts/rework-census.sh` (path of the script), and the
  moved documents: current pointers only.
- `docs/smith-szz/adr/`: `README.md` and `2026-12-08-szz-name.md`.

## Order of work

1. `docs(smith-szz): add intent, spec, plan and ADR for the rename`: this
   section, the ADR, and the move of the documents folder.
2. `refactor(smith-szz): rename smith-maintainability-rework`: the moves of
   the skill and test folders, and the pointers.

## Risks

- A pointer missed: Proof greps for the old name.
- The allowlist line points at a path that no longer exists, so the erasing
  scan reports the call again: Proof runs the scan test.
- Layer 1 commit subjects above keep the old name as history.

## Proof

- `git grep -n smith-maintainability-rework -- . ':!docs/smith-szz'` prints
  nothing; inside `docs/smith-szz/` it prints only the lines named in
  §pointers-follow.
- `git ls-files | grep smith-maintainability-rework` prints nothing.
- `sh tests/smith-szz/scripts/rework-census.sh` prints `PASS: rework-census`.
- `sh smith-skills/scripts/tests/atomic-hierarchical-names.test.sh` passes.
- `sh smith-ctx-claude/scripts/tests/erasing-calls.test.sh` passes.
- `sh tools/test/run.sh --all` passes.

## Definition of done

Everything the repository requires of every change: `smith-dev` quality
gates, `smith-preflight` GO, and the `smith-review` receipt.
