# Intent: smith-ctx-orca, starting a successor session in an Orca host

## Problem

When a context reset is due in a session hosted in Orca, the work has to
continue in a new session of the same worktree. No skill says how. The
general `smith-ctx` must not name a harness, and the Claude Code member
`smith-ctx-claude` holds Claude Code mechanics, while the Orca launch works
for any agent Orca hosts.

## Proposed outcome

- A member skill `smith-ctx-orca` that says: after the checkpoint's Reload
  block is output, start the successor with
  `orca agent launch --agent «the same agent» --worktree current`, with the
  Reload block's resume instruction as the prompt.
- Every flag in it is one that `orca agent launch --help` prints, checked
  against Orca 1.4.310.
- No other skill names Orca or an `orca` command.

## Affected users and systems

- People who run agents in Orca, whatever the agent.
- The catalog line of `README.md`.

## Constraints

- The member name and its place in the family are decided in
  [2026-12-08-context-layer-split](../smith-ctx/adr/2026-12-08-context-layer-split.md).
- `smith-checkpoint` stays free of harness commands
  ([2026-12-15-successor-after-checkpoint](adr/2026-12-15-successor-after-checkpoint.md)).
- The command routing of a local setup is not named in the repository.
- The profile guard is not restated here.

## Open questions

- Whether the successor-after-checkpoint decision is confirmed (ADR status
  proposed). It also answers the open question in the `smith-checkpoint`
  documents about a handover step, without changing them.

## Out of scope

- Any change of `smith-checkpoint/SKILL.md`.
- Launching a successor from a hook (`smith-ctx-claude/scripts/enforce-clear.sh`).
- A launch that carries the profile of a Claude Code session.

## 2026-12-17: worker interactive-authentication channel

### Problem

`smith-ctx-orca/SKILL.md` does not state how an Orca worker that
encounters an interactive step it cannot complete reaches the user.

### Proposed outcome

- A section "Reaching the User" in `smith-ctx-orca/SKILL.md` stating that
  the worker asks its coordinator with `orca orchestration ask` and ends
  its turn.

### Affected users and systems

- Every Orca-hosted session that dispatches workers.

### Constraints

- The text names only Orca facts.

### Open questions

None.

### Out of scope

- The general criterion: `smith-ctx/SKILL.md`.
- Claude Code mechanics: `smith-ctx-claude/REFERENCE.md`.
