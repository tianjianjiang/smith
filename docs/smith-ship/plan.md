# Plan: smith-ship size signal (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-ship/SKILL.md`: the "Decompose first" bullet gains the size sentence and its citation.
- `docs/smith-ship/`: these documents and `adr/`.

## Order of work

1. `docs(smith-ship): add intent, spec, plan and ADR for the size signal`.
2. `feat(ship): add a size signal to decompose first`.

## Risks

- The figure comes from a study of lines under inspection in one product group with one tool; a git diff counts differently. The citation states what the source says and no more.
- Counting tests makes a test-heavy change reach the figure sooner. The ADR records this as a consequence.

## Proof

- `git grep -n "about 400 changed lines" -- smith-ship/SKILL.md` prints one line.
- `git grep -n "numstat" -- smith-ship/SKILL.md` prints the counting sentence, which names tests as counted.
- `git grep -n -E "\b(100|300|1000)\b" -- smith-ship/SKILL.md` prints nothing from the size sentence.
- `git diff origin/main -- smith-ship/SKILL.md` touches only the "Decompose first" bullet.
- `git grep -n "pp. 80-81" -- smith-ship/SKILL.md` prints the citation line.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-13: correction of two citations

`smith-ship/SKILL.md` no longer cites a step number of `smith-review` (it names "Record the receipt" and "Define done first") and gives `smith-gh-pr/references/STACKS.md` as a complete locator.
