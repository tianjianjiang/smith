# Intent: smith-subagents delegation interactivity and return hand-off

## 2026-12-17 — Interactive steps a delegate cannot complete

### Problem

A delegated task that encounters an interactive step the delegate cannot
complete has no rule telling the main thread what to include in the spawn
prompt or how to handle the return. The subagent records the step as blocked and the
main thread relays it, instead of handing off to the user.

### Proposed outcome

- A spawning rule in `smith-subagents/SKILL.md` telling the main thread to
  state in the prompt what the subagent returns on an interactive step.
- A return rule in `smith-subagents/SKILL.md` telling the main thread to
  hand off to the user when a return names such a step.
- Checklist items summarising both rules.

### Affected users and systems

- Every session that spawns subagents, through `smith-subagents/SKILL.md`.

### Constraints

- The text names no harness, tool or product command.
- The contract template is not extended (a separate decision).
- The general delegation criterion lives in `smith-ctx/SKILL.md`, not here.

### Open questions

- Whether the contract template should carry an interactive-authentication
  clause (deferred; see ADR
  `2026-12-17-contract-template-not-extended.md`).

### Out of scope

- Harness-specific mechanics (Claude Code `AskUserQuestion`, Orca
  `orca orchestration ask`): those belong in `smith-ctx-claude` and
  `smith-ctx-orca`.
- Browser hand-off pre-checks: those belong in `smith-mcp-browser`.

## 2026-12-21 — Review-loop pointer names only the general rule

### Problem

"Multi-Round Review Discipline" in `smith-subagents/SKILL.md` points at two
rules of `smith-review/SKILL.md`. One of them, "Effort level in iterative
reviews", no longer lives there: the split of `smith-review` moved it to
`smith-review-claude/SKILL.md`, a skill of one harness. The pointer is
stale. The section also repeats a summary of the rules it points at, so a
change in the owning skill leaves a second copy to correct.

### Proposed outcome

- The section points only at "One instance per tool per round" in
  `smith-review/SKILL.md`, which owns the loop.
- The section holds no summary of that rule and no effort-level pointer.
- Effort level for review stays in `smith-review-claude/SKILL.md` only.

### Affected users and systems

- Every session that spawns review tools in an iterative loop, through
  `smith-subagents/SKILL.md`.

### Constraints

- A general skill names no harness detail; pointing at both skills would
  name a harness-specific skill.
- A general skill holds pointers, not copies.

### Open questions

- None.

### Out of scope

- The wording of `smith-review/SKILL.md` and `smith-review-claude/SKILL.md`.
- Pointing at `smith-review-claude/SKILL.md` from this skill (rejected).
