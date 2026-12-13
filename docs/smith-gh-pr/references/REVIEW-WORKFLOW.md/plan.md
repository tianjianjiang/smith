# Plan: smith-gh-pr review workflow wording (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-gh-pr/references/REVIEW-WORKFLOW.md`: the low-severity default, the auto-address workflow, the cloud deep-review section.
- `smith-gh-pr/SKILL.md`: the heading and text of the cloud deep-review section.
- `docs/smith-gh-pr/references/REVIEW-WORKFLOW.md/`: these documents. No ADR: the change corrects wording to match existing rules and holds no decision that outlives it.

## Order of work

1. `docs(smith-gh-pr): add intent, spec and plan for review workflow wording`.
2. `docs(smith-gh-pr): fix review workflow labels, scope and ultrareview`: the three edits. The checks are the Proof commands below; no test file is added (see `intent.md`, Out of scope).

## Risks

- The official page is a research preview and may rename the command again; the retrieval date in the text shows what was read.
- The Proof commands grep phrases; they pin the three rules, not the surrounding prose.

## Proof

Each command runs at the repository root; each fails at `origin/main` and gives the stated result after the change.

1. `git grep -n "Info/Nitpick" -- smith-gh-pr` prints nothing.
2. `git grep -c "Optional, Nit or FYI" -- smith-gh-pr/references/REVIEW-WORKFLOW.md` prints a count of 1 or more.
3. `git grep -n "pre-existing" -- smith-gh-pr/references/REVIEW-WORKFLOW.md` prints the opening line of step 4 of the auto-address workflow; the next lines of that step cite `path:line` and `"Review scope"` (`git grep -n -A3 "report it as pre-existing" -- smith-gh-pr/references/REVIEW-WORKFLOW.md`).
4. `git grep -n "^## /ultrareview" -- smith-gh-pr` prints nothing.
5. `git grep -c "^## /code-review ultra — Cloud Deep-Review$" -- smith-gh-pr/SKILL.md smith-gh-pr/references/REVIEW-WORKFLOW.md` prints a count of 1 for each file.
6. `git grep -n "is an alias\|retrieved 2026-12-06" -- smith-gh-pr` prints the line that names `/ultrareview` as an alias in each file and the line of `REVIEW-WORKFLOW.md` that cites https://code.claude.com/docs/en/ultrareview with its retrieval date.
7. `sh tools/test/run.sh --all` ends with `ALL PASS`.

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

- `smith-gh-pr/references/REVIEW-WORKFLOW.md`: the tool name.
- `docs/smith-gh-pr/references/REVIEW-WORKFLOW.md/`: these documents. No ADR: the change records no decision that outlives it.

### Order of work

1. `docs: add intent, spec and plan for the Agent tool name`.
2. `fix: name the subagent tool Agent in four skill files`.

### Risks

The word "Task" also names a task list or an ordinary task; only the tool name changes.

### Proof

- `git grep -c 'Task tool' -- smith-gh-pr/references/REVIEW-WORKFLOW.md` prints nothing and exits 1 (§subagent-tool-name).
- `git grep -c 'Agent tool' -- smith-gh-pr/references/REVIEW-WORKFLOW.md` prints `smith-gh-pr/references/REVIEW-WORKFLOW.md:1`.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-13: correction of three citations

`smith-gh-pr/references/REVIEW-WORKFLOW.md` no longer cites a step number of `smith-review`; it names "Define done first".
