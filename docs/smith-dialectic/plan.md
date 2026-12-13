# Plan: Subagent Mode of smith-dialectic (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `docs/smith-dialectic/`: `intent.md`, `spec.md`, this file,
  `adr/README.md` and `adr/2026-12-13-subagent-returns-not-asks.md`.
- `evals/smith-dialectic/SKILL.md/`: `eval.yaml` and `cases/`
  (`manual-grilling.yaml`, `subagent-mode-returns.yaml`), ported from the
  branch `feat/dialectic-subagent-mode` with the same engine and judge model.
- `smith-dialectic/SKILL.md`: the "Based on" link pinned to a commit of the
  upstream grilling skill; one sentence at the top of "Interview Protocol";
  the wording of step 2 of the interview; the section "Subagent Mode"; one
  sentence at the start of "Before You Finish"; one line in "Related".

Not shipped from that branch: the shell test (a wording test), the anchor,
its lock file and script, the runner commits, the anchor case.

## Order of work

1. `docs(smith-dialectic): add intent, spec, plan and ADR` (this folder).
2. `test(evals): add smith-dialectic behaviour cases for subagent mode`:
   the cases and `eval.yaml`, before the skill text.
3. `feat(smith-dialectic): add a Subagent Mode`: the skill text.

## Risks

- A sentence that restates an always-loaded skill. Steps 1 and 3 of the
  interview keep their original words; only step 2 gains a clause.
- A case that cannot fail the version before the change. The cases ran on the
  branch against its baseline; no live run is made here, so the goal rule is
  not re-shown (no paid run).
- The skill grows. Tokens are measured before and after (`cl100k_base`).

## Proof

- `sh tools/eval/run.sh --list` prints `behaviour	evals/smith-dialectic/SKILL.md/eval.yaml`.
- `sh tools/eval/run.sh --check` exits 0.
- `sh tests/tools/eval/run.sh` passes.
- `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-axiom-identifier/scripts/verify-anchors.sh`
  exits 0; ``grep -c 'smith-dialectic/SKILL.md#' smith-dialectic/SKILL.md`` prints 0.
- `git grep -n -i -E 'claude code|\bpi\b|orca|Agent tool|Task tool' -- smith-dialectic/SKILL.md`
  prints nothing.
- `git ls-files | grep -c 'dialectic-subagent-mode.test'` prints 0, and
  `git ls-files | grep -c anchors.lock` prints 0.
- `node smith-ctx-claude/scripts/skill-lint.mjs smith-dialectic/SKILL.md`
  reports 0 findings.
- `sh tools/test/run-affected.sh origin/main` passes.
- Tokens of `smith-dialectic/SKILL.md` before and after, by
  `uv run --with tiktoken` (`cl100k_base`): 827 before, 1420 after.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
