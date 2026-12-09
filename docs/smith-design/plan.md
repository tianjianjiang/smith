# Plan: smith-design refers to smith-principles for SOLID (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-design/SKILL.md`: the SOLID list of "Before You Finish".
- `docs/smith-design/`: these documents. No ADR here: the decision is
  `docs/smith-principles/adr/2026-11-27-solid-one-home.md`.

## Order of work

1. `docs(smith-design): add intent, spec and plan for SOLID reference`.
2. `docs(smith-design): refer to smith-principles for SOLID`.

## Risks

- A reader of `smith-design` alone sees one line instead of five;
  `smith-principles` is always loaded, so its Checks are at hand.

## Proof

- `git grep -c '@smith-principles/SKILL.md' smith-design/SKILL.md` prints at
  least `1`.
- `git grep -c -e 'Apply Single Responsibility' -e 'Design for extension without modification' -e 'Ensure subtypes are substitutable' -e 'Prefer small, focused interfaces' -e 'Depend on abstractions, not implementations' smith-design/SKILL.md`
  prints nothing and exits 1.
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

- `smith-design/SKILL.md`: the tool name.
- `docs/smith-design/`: these documents. No ADR: the change records no decision that outlives it.

### Order of work

1. `docs: add intent, spec and plan for the Agent tool name`.
2. `fix: name the subagent tool Agent in four skill files`.

### Risks

The word "Task" also names a task list or an ordinary task; only the tool name changes.

### Proof

- `git grep -c 'Task tool' -- smith-design/SKILL.md` prints nothing and exits 1 (§subagent-tool-name).
- `git grep -c 'Agent tool' -- smith-design/SKILL.md` prints `smith-design/SKILL.md:1`.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
