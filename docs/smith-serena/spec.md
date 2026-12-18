# Spec: Serena's root stays at the primary checkout

Decision: [2026-11-24-serena-root-primary](adr/2026-11-24-serena-root-primary.md).

## Requirements

### SR-1

The text of `smith-serena/SKILL.md` "Worktrees and Serena's Root" shall
state that Serena's root is the primary checkout and never a worktree.

- Given the section "Worktrees and Serena's Root" of `smith-serena/SKILL.md`
- When it is read
- Then its first paragraph says the root is kept at the primary checkout,
  never at a worktree.

### SR-2

When a session started in a worktree, the text of that section shall give
the recovery order: a new session from the primary checkout, then
`EnterWorktree`; the checkpoint and the resume step are conditional
(SR-6).

- Given a session that Serena rooted at a worktree
- When the section is followed
- Then the user is asked to start a new session from the primary checkout,
  and `EnterWorktree path=«worktree»` comes after it.

### SR-3

`smith-serena/references/HOOKS.md`, `smith-worktree/SKILL.md` and `README.md`
shall describe `link-worktree-memories` as a safety net for a session started
in a worktree, never as the supported way to share memories.

- Given those three files
- When the text on `link-worktree-memories` is read
- Then each calls it a safety net for that breach and none calls a worktree
  root supported.

### SR-4

If a worktree's `.serena/memories` holds files, then
`smith-serena/scripts/link-worktree-memories.sh` shall leave it unchanged
and its message shall tell the user to start the new session from the
primary checkout.

- Given a linked worktree whose `.serena/memories` holds `local_note.md`
- When the SessionStart hook runs there
- Then the folder and file are unchanged, and the output contains "NOT linked"
  and "new session from the primary checkout".

Carried out by `tests/smith-serena/scripts/link-worktree-memories.sh`,
case "non-empty worktree folder is left alone with a warning". SR-1 to SR-3
are text requirements, checked by the `grep` commands under Proof in
[plan.md](plan.md).

## Addendum 2026-12-06: a mid-session MCP restart

### SR-5

When the Serena MCP server restarts mid-session, the text of
`smith-serena/SKILL.md` "Worktrees and Serena's Root" shall tell the reader
to check Serena's active project with `get_current_config` and, if it is a
worktree, to follow the recovery order of SR-2.

- Given the section "Worktrees and Serena's Root"
- When it is read for the case of an MCP restart
- Then it names `/mcp` reconnect and `/reload-plugins`, `get_current_config`,
  and the recovery order of SR-2.

Text requirement, checked by the `grep` commands under Proof in
[plan.md](plan.md).

## Addendum 2026-12-10: the checkpoint before a restart is conditional

### SR-6

When a session started in a worktree, the text of
`smith-serena/SKILL.md` "Worktrees and Serena's Root" shall tell the reader
to run `/smith-checkpoint` before the restart only if the session already
holds work worth carrying, or if `link-worktree-memories`
(`smith-serena/scripts/link-worktree-memories.sh`) warned that the
worktree's memories were not linked; otherwise the reader restarts from the
primary checkout at once. It shall tell the reader to resume with the Reload
block's `/smith-recon` line only when a checkpoint was written.

- Given a session started in a worktree, holding no work worth carrying,
  and no warning from `link-worktree-memories`
- When the bullet "Session started in a worktree" is followed
- Then no `/smith-checkpoint` is run and the user is asked to restart from
  the primary checkout.

- Given the same session, with the warning "NOT linked" from
  `link-worktree-memories`
- When the bullet is followed
- Then `/smith-checkpoint` runs first, to relocate the worktree-local
  memories, and the resume line of its Reload block is used after the restart.

Text requirement, checked by the `grep` commands under Proof in
[plan.md](plan.md).

## 2026-12-18: the Basic-Memory bullet points to smith-bm

The bullet of `smith-serena/SKILL.md` that described the Basic-Memory store is now a pointer to `smith-bm`, and the line that Serena memories are typically gitignored moved here from `smith-checkpoint`. The spec is [`docs/smith-bm/spec.md`](../smith-bm/spec.md).
