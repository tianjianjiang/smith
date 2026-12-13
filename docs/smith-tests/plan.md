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

## 2026-12-09: loops point to the objective anchors

### Files that change

- `smith-tests/SKILL.md`, `smith-validation/SKILL.md`,
  `smith-checkpoint/SKILL.md`: the sentences that restate done or a
  stopping rule, and the notice line.
- `docs/smith-tests/`: this section of `intent.md`, `spec.md` and
  `plan.md`, and the ADR.
- `docs/smith-checkpoint/`, `docs/smith-validation/`: a dated section
  in each `intent.md`, `spec.md` and `plan.md` that points here.

### Order of work

One pull request, two commits:

1. `docs: record loop pointers to the objective anchors` (intent, spec,
   plan, ADR).
2. `docs: point loop skills to the objective anchors` (the three
   `SKILL.md` files).

### Risks

- A change to either anchor's section changes its hash; the check below
  fails until the three files carry the new id.
- The checkpoint audit keeps its early-end condition as its own criterion;
  its round limit of three is the default of the stopping rule.
- The always-loaded cost is unchanged; each skill grows by two 64-character
  hashes.

### Proof

Run from the repository root.

- `grep -c 'stopping-rule-v0.2.0' smith-tests/SKILL.md smith-validation/SKILL.md smith-checkpoint/SKILL.md`
  prints `1` for each file.
- `grep -c 'objective-specification-v0.2.0' smith-tests/SKILL.md smith-validation/SKILL.md smith-checkpoint/SKILL.md`
  prints `1` for each file.
- `grep -c 'iterate until' smith-tests/SKILL.md smith-validation/SKILL.md`
  prints `0` for each file.
- `grep -c -e 'Ralph' -e '<promise>' smith-tests/SKILL.md smith-validation/SKILL.md`
  prints `0` for each file; `grep -c -x '## Test-and-Fix Loop' smith-tests/SKILL.md`
  and `grep -c -x '## Debugging Loop' smith-validation/SKILL.md` print `1`.
- `grep -c 'its own criterion is that every test passes' smith-tests/SKILL.md`
  and `grep -c 'its own criterion is that the root cause is found' smith-validation/SKILL.md`
  print `1` (§own-criterion).
- `grep -c 'the rounds end with a round' smith-checkpoint/SKILL.md` prints
  `0`; `grep -c 'the round limit is' smith-checkpoint/SKILL.md` prints
  `0`; `grep -c 'round limit is a parameter of the loop' smith-tests/SKILL.md smith-validation/SKILL.md`
  prints `0` for each file.
- `grep -c -x 'Pointers in this file need the smith-axiom skills; if one is not loaded, stop and ask the user.' smith-tests/SKILL.md smith-validation/SKILL.md smith-checkpoint/SKILL.md`
  prints `1` for each file.
- `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.
- `git diff origin/main...HEAD --name-only | grep -E '^(smith-guidance|smith-sdlc|smith-ralph)/|\.(sh|mjs|py)$'`
  prints nothing, and `git diff origin/main...HEAD --name-only -- smith-review smith-axiom-objective`
  prints only the two `SKILL.md` files (the `stopping-rule` anchor and its pointer).
- `node smith-ctx-claude/scripts/skill-lint.mjs` on the three files prints
  `0 findings`.
- `sh tools/test/run.sh --all` ends with `ALL PASS`.

### Definition of done

The shared objective specification is
the `objective-specification` anchor of `smith-axiom-objective/SKILL.md`. Checked for every
change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
