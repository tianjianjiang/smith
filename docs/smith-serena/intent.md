# Intent: Serena's root stays at the primary checkout

Status: proposed on 2026-12-06.

## Problem

`smith-serena/SKILL.md` said of a session started in a worktree that
"Serena roots there", and `smith-serena/references/HOOKS.md`,
`smith-worktree/SKILL.md` and `README.md` presented the
`link-worktree-memories` hook as the way a worktree shares memories. Those
texts treat a Serena root inside a worktree as a supported case. A worktree
is temporary, so memories written under that root are lost with it, and
Serena holds a second project for one repository.

## Proposed outcome

- Every text that names Serena's root says it is the primary checkout,
  never a worktree.
- A session started in a worktree has one documented way out, in the order
  that works: run `/smith-checkpoint` in the worktree, start a new session
  from the primary checkout, resume from the checkpoint's Reload block, then
  enter the worktree.
- `link-worktree-memories` is described, and reports itself, as a safety net
  for that breach, not as the supported route.

## Affected users and systems

Users who start Claude Code from a worktree directory; `smith-serena`,
`smith-worktree`, the hook table in `README.md`, and the message of
`smith-serena/scripts/link-worktree-memories.sh`.

## Constraints

- Wording stays within the existing sections; no new skill, hook or file.
- The hook's behaviour (link, no-op, refusal) does not change; only its
  refusal message does.

## Open questions

None.

## Out of scope

- The checkpoint specification stale references (a separate change).
- Preventing Serena from rooting at a worktree: not possible from a hook;
  `smith-serena/references/HOOKS.md` records the upstream limitation.
- Items of the origin list already on `origin/main`: none. At `origin/main`
  `smith-serena/SKILL.md` "Worktrees and Serena's Root" still reads "Serena
  roots there; `link-worktree-memories` links its `.serena/memories` to the
  primary's", so the rule is not yet merged.

## Addendum 2026-12-06: a mid-session MCP restart

### Problem

`smith-serena/SKILL.md` "Worktrees and Serena's Root" covers a session
started in a worktree and `EnterWorktree` mid-session, not an MCP restart
(`/mcp` reconnect, `/reload-plugins`). `smith-serena/references/HOOKS.md`
"Known limits" records that the root after such a restart is not verified,
so a session can end up rooted at a worktree without a start there.

### Proposed outcome

The section says what to do after an MCP restart: check which project
Serena has active, and treat a worktree as active exactly like a session
started in a worktree.

Decided 2026-12-08: no setting of Serena chooses the primary checkout as the
project root, so the rule text, the hook and the restart stay the design.

### Constraints

Wording only, inside the existing section. No hook or script: a hook cannot
call an MCP tool, and the root fix stays the one of
[2026-11-24-serena-root-primary](adr/2026-11-24-serena-root-primary.md).

### Open questions

- The root after an MCP restart, and `rename_symbol` across nested
  worktrees, need a new Claude Code session to observe; both stay under
  "Known limits" in `smith-serena/references/HOOKS.md`.
- Whether a Serena option can stop it treating a `.git` file as a project
  root: not checked; none is built.

### Out of scope

- A prune hook for worktree entries in Serena's registry:
  [2026-12-06-no-registry-prune](adr/2026-12-06-no-registry-prune.md).
- Stopping the `link-worktree-memories` hook from allowing a new
  `.serena/project.yml`: the hook runs at SessionStart after Serena has
  started, and `smith-serena/scripts/link-worktree-memories.sh` touches only
  `.serena/memories`, so nothing to change.
- Already merged: the primary-checkout rule text, the hook message and its
  test (`origin/main` f0afc476).

## Addendum 2026-12-10: the checkpoint before a restart

### Problem

`smith-serena/SKILL.md` "Worktrees and Serena's Root" and the first option
of [2026-11-24-serena-root-primary](adr/2026-11-24-serena-root-primary.md)
require `/smith-checkpoint` before every restart from a worktree. A session
with nothing to carry, and with its memories linked, pays a checkpoint for
no gain.

### Proposed outcome

- The ADR is accepted.
- The checkpoint is conditional: run it first only when the session already
  holds work worth carrying, or when `link-worktree-memories` warned that the
  worktree's memories were not linked, since they are then worktree-local
  and only the checkpoint relocates them. Otherwise restart from the primary
  checkout and enter the worktree.
- The resume line of the Reload block is used only when a checkpoint was
  written.

### Constraints

Wording only, in the bullet and in the ADR. The warning is the one printed by
`smith-serena/scripts/link-worktree-memories.sh`; it is not changed.

### Open questions

None.

### Out of scope

- The `link-worktree-memories` message and the hook: unchanged.

## 2026-12-18: the Basic-Memory bullet points to smith-bm

The bullet of `smith-serena/SKILL.md` that described the Basic-Memory store is now a pointer to `smith-bm`, and the line that Serena memories are typically gitignored moved here from `smith-checkpoint`. The intent is [`docs/smith-bm/intent.md`](../smith-bm/intent.md).
