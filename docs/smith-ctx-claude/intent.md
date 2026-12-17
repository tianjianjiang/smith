# Intent: the Stop hook text says what the hook gives

## Problem

The context skill tells the agent that, when the Stop hook blocks, the hook
hands over the checkpoint label, the plan path and the body path. The block
message does not: it says to checkpoint the session and gives neither the
label nor the plan path. An agent that waits for them waits for nothing, or
invents them. One trigger-eval query for the checkpoint skill repeats the
same claim.

## Proposed outcome

- The skill says that the label and the plan path are chosen by the rules of
  the checkpoint skill, and that the stop block message gives neither.
- The skill keeps pointing to the one place that says what the hook does
  at each stop, and does not restate it.
- The eval query describes the situation without a hand-over of label and
  plan path, and still triggers the checkpoint skill.

## Affected users and systems

- Agents that read the context skill when the Stop hook blocks.
- The trigger eval of the checkpoint skill and its recorded runs.

## Constraints

- Only the stale lines change.
- Recorded eval results are history and are not edited.

## Open questions

None.

## Out of scope

- The recorded eval runs hold the prompt fingerprint of the old query. They
  stay, and no longer match the reworded query until the eval is run again.
- Other lines of the context skill (another change edits them).

## 2026-12-15: Claude Code-only content from AGENTS.md lands in REFERENCE.md

### Problem

`AGENTS.md` is read by every harness. It holds Claude Code-only parts that
belong in this skill. The decision is
[2026-12-08-claude-code-parts-out](../AGENTS.md/adr/2026-12-08-claude-code-parts-out.md).

### Proposed outcome

- `REFERENCE.md` "Skills Directory Integration" states how to invoke a skill
  in Claude Code, and where the instruction-file loading, the guard hooks and
  the checkpoint prerequisites are documented, by pointer to the owning
  skills.
- `SKILL.md` and the skill description do not change.

### Affected users and systems

- Readers of `REFERENCE.md` in Claude Code; the read is on demand.

### Constraints

- No rule that `smith-checkpoint`, `smith-git` or `smith-worktree` holds is
  copied.

### Open questions

None.

### Out of scope

- Whether the curated catalog in `REFERENCE.md` matches the skill folders.
- The Stop-hook text and the always-loaded list, settled by the sections
  above.

## 2026-12-15: who executes a reset in Claude Code

### Problem

`smith-ctx` no longer says who executes a context reset. In Claude Code the
answer is `/clear`, or the successor session that the Stop hook's launcher
starts, and the launcher must not start one when the profile cannot be shown
to stay the same.

### Proposed outcome

`smith-ctx-claude/SKILL.md` says so in one paragraph outside "Stop Hook (60%)".
The guard itself is built by another change.

### Affected users and systems

- Readers of `smith-ctx-claude/SKILL.md` in Claude Code.

### Constraints

- "Stop Hook (60%)", the scripts and their tests do not change.
- The decision is
  [2026-12-08-context-layer-split](../smith-ctx/adr/2026-12-08-context-layer-split.md).

### Open questions

None.

### Out of scope

- The profile guard (`smith-ctx-claude/scripts/enforce-clear.sh`).

## 2026-12-17: interactive-authentication constraint for Claude Code

### Problem

`smith-ctx-claude/REFERENCE.md` "Agent Dispatch Protocol" does not state
that a Claude Code subagent has no `AskUserQuestion` and cannot reach the
user, so the main thread has no harness-specific guidance on keeping
interactive-authentication work in the main conversation.

### Proposed outcome

- A "Reaching the User" paragraph in "Agent Dispatch Protocol" stating the
  constraint and the consequence.

### Affected users and systems

- Every Claude Code session that dispatches subagents.

### Constraints

- The text names only Claude Code facts.

### Open questions

None.

### Out of scope

- The general criterion: `smith-ctx/SKILL.md`.
- Orca worker channel: `smith-ctx-orca/SKILL.md`.
