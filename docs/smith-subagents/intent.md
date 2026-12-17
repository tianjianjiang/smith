# Intent: smith-subagents delegation interactivity and return hand-off

## 2026-12-17 — Interactive steps a delegate cannot complete

### Problem

A delegated task that encounters an interactive step the delegate cannot
complete (interactive authentication, a question only the user can answer)
has no rule telling the main thread what to include in the spawn prompt or
how to handle the return. The subagent records the step as blocked and the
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
