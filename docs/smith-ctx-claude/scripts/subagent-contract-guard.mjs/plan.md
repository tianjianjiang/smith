# Plan: state the Workflow limit of the subagent-contract check (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-preflight/SKILL.md`: limits paragraph of subagent-contract.
- `smith-ctx-claude/references/HOOKS.md`: verdict paragraph, the
  hook-firing sentence, checklist entry 20.
- `smith-subagents/SKILL.md`: enforcement paragraph.
- `docs/smith-ctx-claude/scripts/subagent-contract-guard.mjs/`: these
  documents.

## Order of work

1. `docs(smith-ctx-claude): add intent, spec, ADRs and plan for the Workflow limit`.
2. `docs(smith-ctx-claude): name the Workflow channel as unchecked`: the
   three files above, in one commit.

## Risks

- A later check-and-block change makes these sentences stale; its ADR then
  supersedes `adr/2026-12-06-workflow-docs-only.md` and edits them.
- `smith-subagents/SKILL.md` and `smith-preflight/SKILL.md` are skills;
  added text stays short.

## Proof

- `rg -n 'Workflow' smith-preflight/SKILL.md smith-subagents/SKILL.md`
  prints a line in each subagent-contract passage (§preflight-names-workflow,
  §subagents-names-workflow).
- `rg -n 'Workflow' smith-ctx-claude/references/HOOKS.md` prints the verdict
  paragraph, the hook-firing sentence and checklist entry 20
  (§hooks-names-workflow, §checklist-workflow-step).
- `rg -n -A3 'Not covered: anything' smith-ctx-claude/references/HOOKS.md`
  prints the sentence that says firing inside `Workflow` is not documented
  and was not observed (§hooks-firing-not-asserted).
- `rg -n 'SPAWN_TOOLS =' smith-ctx-claude/scripts/subagent-contract-guard.mjs`
  prints `new Set(["Agent", "Task"])` (§guard-unchanged).
- `sh smith-ctx-claude/scripts/tests/subagent-contract-guard.test.sh` prints
  `PASS: subagent-contract-guard`; `sh smith-ctx-claude/scripts/tests/run.sh`
  exits 0.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
