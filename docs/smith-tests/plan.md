# Plan: descriptive and meaningful phrases, DAMP, over DRY in smith-tests (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-tests/SKILL.md`: one bullet in "CRITICAL".
- `docs/smith-tests/`: these documents and `adr/`.

## Order of work

One pull request, two commits:

1. `docs(smith-tests): record DAMP rule wording and accept the ADR`
   (intent, spec, plan and ADR).
2. `docs(smith-tests): use the recorded wording of the DAMP rule`
   (`smith-tests/SKILL.md`).

## Risks

- The skill is loaded on every test task; the rule stays one line.
- No test compares document wording. The Proof commands below are the
  checks until a verify tool for wording exists.
- `smith-tests/SKILL.md` holds no anchors, so no hash changes.

## Proof

Run from the repository root; each command prints what follows it.

- Bullet present once, on one line, with the exact wording:
  `grep -c -F -x -e '- In tests prefer descriptive and meaningful phrases (DAMP) over DRY: each case writes its own fixture and expected output in full and reads as a complete specification; name only values that are true invariants of the logic under test; duplication is acceptable when it keeps each case independently understandable.' smith-tests/SKILL.md`
  prints `1`; it prints nothing when the bullet is absent.
- The ADR quotes the same sentence (`§wording-exact`):
  `grep -c -F 'In tests prefer descriptive and meaningful phrases (DAMP) over DRY: each case writes its own fixture and expected output in full and reads as a complete specification; name only values that are true invariants of the logic under test; duplication is acceptable when it keeps each case independently understandable.' docs/smith-tests/adr/2026-12-06-damp-over-dry.md`
  prints `1`.
- DAMP only in `smith-tests` (`§tests-only`):
  `git grep -l DAMP -- smith-principles smith-tests` prints `smith-tests/SKILL.md`
  only.
- The skill-lint hook accepts the line:
  `node smith-ctx-claude/scripts/skill-lint.mjs smith-tests/SKILL.md`
  prints `0 findings`.
- `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-10: the subagent tool is named Agent

### Files that change

- `smith-tests/SKILL.md`: the tool name.
- `docs/smith-tests/`: these documents. No ADR: the change records no decision that outlives it.

### Order of work

1. `docs: add intent, spec and plan for the Agent tool name`.
2. `fix: name the subagent tool Agent in four skill files`.

### Risks

The word "Task" also names a task list or an ordinary task; only the tool name changes.

### Proof

- `git grep -c 'Task tool' -- smith-tests/SKILL.md` prints nothing and exits 1 (§subagent-tool-name).
- `git grep -c 'Agent tool' -- smith-tests/SKILL.md` prints `smith-tests/SKILL.md:1`.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
