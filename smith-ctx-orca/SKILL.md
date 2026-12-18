---
name: smith-ctx-orca
description: Successor session for a context reset in an Orca host. Use when a context reset is suggested or done in a session hosted in Orca, or when a fresh agent must continue the work of this session in the current Orca worktree.
---

# Orca Context Management

**Prerequisites:** @smith-ctx/SKILL.md
**Checked against:** Orca 1.4.310 (`orca --version`); every flag below is printed by `orca agent launch --help` at that version.

## Successor Session

Start the successor in the same worktree:

1. Run `/smith-checkpoint` and output its Reload block (`@smith-checkpoint/SKILL.md`)
2. `orca agent launch --agent «the same agent» --worktree current --prompt «the resume instruction of the Reload block» --json`
3. Add `--surface chat|terminal` only when the user asked for one
4. When the reply is lost, re-issue the same command with `--retry-launch «operationId»` from the error; never launch again without it
5. State in the reply that the successor started (`outcome.kind` says chat or terminal), then do no further work in this session

## Reaching the User

A worker that needs the user asks its coordinator with
`orca orchestration ask` and ends its turn.

## Terminal Input

Text sent with `orca terminal send` holds no heredoc: the shell waits for the
terminator line and hangs if it does not arrive. This is the case Orca's
orchestration skill means when it forbids heredocs.

## Related

- @smith-ctx/SKILL.md - what a handoff keeps and omits
- @smith-checkpoint/SKILL.md - the Reload block
