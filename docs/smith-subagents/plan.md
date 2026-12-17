# Plan: smith-subagents delegation interactivity and return hand-off

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## 2026-12-17 — Interactive steps a delegate cannot complete

### Files that change

- `smith-subagents/SKILL.md`: one bullet in "Spawning: scope and tools",
  one bullet in "Returns: findings, not actions", two checklist items in
  "Before You Finish".
- `docs/smith-subagents/`: these documents and one ADR.

### Order of work

1. `docs(smith-subagents): intent, spec, plan and ADR for interactive-step gaps`
2. The skill change, together with the other skills of this package.

### Risks

- The spawning rule depends on the general criterion in `smith-ctx`; if
  that change is reverted, this rule still holds but lacks its upstream.
- No script or hook enforces these rules; they are natural language.

### Proof

Run in the repository root.

1. `git grep -n 'spawn prompt tells the subagent to stop' -- smith-subagents/SKILL.md`
   Expected: one line in "Spawning: scope and tools".
2. `git grep -n 'step only the user can complete is handed off' -- smith-subagents/SKILL.md`
   Expected: one line in "Returns: findings, not actions".
3. `git grep -n 'May need the user' -- smith-subagents/SKILL.md`
   Expected: one line in "Before spawning:".
4. `git grep -n 'Step only the user can complete' -- smith-subagents/SKILL.md`
   Expected: one line in "On return:".

### Definition of done

Per `smith-dev`, `smith-preflight` and `smith-review`.
