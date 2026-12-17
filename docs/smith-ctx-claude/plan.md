# Plan: correct the Stop hook text (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-ctx-claude/SKILL.md`: step 4 of "When stop hook triggers". Today
  it says the label, plan path and body path come "from the hook's invoke
  directive". The stop block reason built in
  `smith-ctx-claude/scripts/enforce-clear.sh` (the `REASON` text) gives
  neither the label nor the plan path; only the later notice that a
  checkpoint is written names the label. The new step says the label and
  plan path are chosen by the rules of `@smith-checkpoint`. The state table
  stays the authority on hook states:
  `smith-ctx-claude/references/auto-context-reset/spec.md` "Stop hook
  states", already pointed to by the skill.
- `smith-ctx-claude/evals/skill-trigger/smith-checkpoint.json`: the one
  query that says the stop hook "handed me a label and a plan path"; the
  new wording keeps "stop hook" and asks the agent to work out the label
  and plan path.
- `docs/smith-ctx-claude/`: these documents.

No ADR: the change holds no decision that outlives it.

## Order of work

1. `docs(smith-ctx-claude): add intent, spec and plan for Stop hook text`.
2. `docs(smith-ctx-claude): say the agent derives the checkpoint label`:
   the two edits.

## Risks

- The reworded query has a new prompt hash, so the entry
  `smith-checkpoint/trigger/5` of the recorded runs under
  `smith-ctx-claude/references/instruction-enforcement/skill-trigger/`
  (`before.jsonl`, `after.jsonl`, `opus-5-5.jsonl`) no longer matches it.
  Those files are not edited; a later eval run records a new baseline.
- The reworded query may lose its trigger; it keeps "stop hook",
  "durable facts", "body file", "save" and "reload block".

## Proof

Run from the repository root. Each "at `origin/main`" result is the same
command on the two files before the change.

1. `grep -c 'invoke directive' smith-ctx-claude/SKILL.md` prints `0`
   (at `origin/main`: `1`).
2. `grep -A3 '^4\. Invoke /smith-checkpoint' smith-ctx-claude/SKILL.md | grep -c '@smith-checkpoint'`
   prints `1` (at `origin/main`: `0`).
3. `grep -c 'auto-context-reset/spec.md` "Stop hook states"' smith-ctx-claude/SKILL.md`
   prints `1`, before and after.
4. `grep -c 'handed me a label' smith-ctx-claude/evals/skill-trigger/smith-checkpoint.json`
   prints `0` (at `origin/main`: `1`).
5. `grep -c 'stop hook' smith-ctx-claude/evals/skill-trigger/smith-checkpoint.json`
   prints `1`, before and after.
6. `python3 -c "import json;json.load(open('smith-ctx-claude/evals/skill-trigger/smith-checkpoint.json'))"`
   exits 0.
7. `sh tools/test/run.sh` (tests reached by changes
   since `origin/main`) prints `ALL PASS` and exits 0.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-13: correction of the always-loaded list

`smith-ctx-claude/skill-gate.json` lists `smith-axiom-identifier`, `smith-axiom-objective` and `smith-removal` under `alwaysLoaded`, as `AGENTS.md` lists them; `tests/smith-ctx-claude/scripts/lib/skills-invoked.sh` carries the case.

## 2026-12-15: Claude Code-only content from AGENTS.md

Files that change: `smith-ctx-claude/REFERENCE.md` only. Order of work, risks
and Proof commands are those of the section of `docs/AGENTS.md/plan.md` dated
2026-12-15, which carries the same change. The definition of done above
applies unchanged.

## 2026-12-15: who executes a reset in Claude Code

Files that change: `smith-ctx-claude/SKILL.md`, one paragraph outside "Stop
Hook (60%)". Order of work, risks, Proof and definition of done are those of
the section of `docs/smith-ctx/plan.md` dated 2026-12-15, which carries the
same change.

## 2026-12-17 — Interactive-authentication constraint

### Files that change

- `smith-ctx-claude/REFERENCE.md`: one paragraph in "Agent Dispatch Protocol".
- `docs/smith-ctx-claude/`: these documents.

### Order of work

1. `docs(smith-ctx-claude): intent, spec, plan for interactive-auth constraint`
2. The skill change, together with the other skills of this package.

### Risks

- None specific; the paragraph states a platform fact.

### Proof

11. `git grep -c 'Reaching the User' -- smith-ctx-claude/REFERENCE.md && git grep -c 'AskUserQuestion' -- smith-ctx-claude/REFERENCE.md`
    Expected: at least 1 each.

### Definition of done

Per `smith-dev`, `smith-preflight` and `smith-review`.
