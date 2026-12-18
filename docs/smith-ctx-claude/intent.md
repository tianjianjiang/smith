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

## 2026-10-02: moved from `smith-ctx-claude/references/instruction-enforcement/intent.md`

### Intent: stop the three mistakes the owner keeps correcting

Author: repository owner. Status: accepted by the owner.

#### Problem

The owner's complaints about the agent that works under these instructions,
in the owner's words:

1. It "always leaves loose ends". Its own report says "unverified" or "not
   checked yet", or asks whether it should check, and then it stops.
2. It "often ignores smith skills". The owner has to name the skill that
   covers the task before the agent loads it.
3. It writes skills "that contain status/date/PR/ticket that should never be
   in skills in the first place".

The instructions already forbid all three. The owner has repeated each
correction across many sessions and the mistakes return.

#### Proposed outcome

- The agent closes what it opened before it ends a turn.
- The agent loads and follows the skill that covers the task without being
  told its name.
- No skill file holds status, a date, or a pull-request or ticket reference.
- What changes follows best practice, and each practice comes with the URL
  of its evidence.
- The owner stops having to make these three corrections.

#### Affected users and systems

- The owner, in every project on this machine.
- This repository: the skills, `AGENTS.md`, the hooks.
- The owner's personal profile: its settings and rule files.
- The project-local skills the owner keeps, untracked, in another
  repository.
- The other two profiles on the machine.

#### Constraints

- Evidence is a primary source read in full, a comparison with published
  skill libraries, a measurement on this machine, and an independent attempt
  to refute the conclusion. A summary of a source is not evidence.
- Point-in-time content leaves the skill files only. The reference documents
  beside them stay.
- Skills that another repository shares with its team are not touched.
- A profile other than the personal one changes only after the owner has
  seen the exact difference and said yes to it.
- This repository is public: no client name, private path or ticket key.
- The owner is not asked to choose how it is done.

#### Open questions

- The same session history shows trouble with checkpoints and plan files.
  That is a separate intent.
