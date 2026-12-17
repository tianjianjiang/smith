# Plan: smith-review-claude (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- New: `smith-review-claude/SKILL.md`, `smith-review-claude/review-tools.json`, `evals/smith-review-claude/SKILL.md/` (`skill-trigger.json`, one behaviour case).
- `smith-review/SKILL.md`, `smith-review/scripts/review-receipt.mjs`, `smith-review/scripts/lib/review-receipt.mjs`, `evals/smith-review/SKILL.md/` (one behaviour case).
- `tests/smith-review/scripts/review-receipt.sh` (generic), `tests/smith-review-claude/review-tools.sh` (the former `tests/smith-review/scripts/review-receipt.sh`, which tests the profile; its subject is `smith-review-claude/review-tools.json`).
- `smith-ctx-claude/REFERENCE.md` (catalog), `README.md` (skill table), `smith-ctx-claude/scripts/tests/erasing-calls.allowlist` (moved test path).
- `docs/smith-review-claude/` and `docs/smith-review/` (dated sections; three ADRs `accepted`).

## Order of work

1. `docs(smith-review-claude): add intent, spec, plan and ADRs for the split`: these documents, the moved ADRs, the status changes.
2. `refactor(smith-review): move the Claude Code review tools to a member`: tests first, then the skill texts, the script, the data file, the catalog and the evals.

## Risks

- A harness other than Claude Code without a member is held to the entry syntax only; a receipt there cannot be checked against a tool list.
- A shell that Claude Code did not spawn lacks `CLAUDECODE` (`spec.md` "Known limit").
- The member's `description` must make Claude Code load it with `smith-review`; it is checked by the skill-trigger case.

## Proof

- `sh tests/smith-review/scripts/review-receipt.sh` prints `PASS: review-receipt`; `sh tests/smith-review-claude/review-tools.sh` prints `PASS: review-tools`; run on the tree of `origin/main` plus the tests, both fail.
- `sh tests/smith-preflight/scripts/verify-review-receipt.sh` prints `PASS: verify-review-receipt`.
- `git grep -n "/code-review\|pr-review-toolkit\|coderabbit" -- smith-review` prints nothing outside `smith-review/references/`.
- `sh tools/test/run.sh --all` ends with all tests passing.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
