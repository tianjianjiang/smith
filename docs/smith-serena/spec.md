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
the recovery order: `/smith-checkpoint` in the worktree, a new session from
the primary checkout, resume from the Reload block, then `EnterWorktree`.

- Given a session that Serena rooted at a worktree
- When the section is followed
- Then the steps run in that order, and `/smith-checkpoint` comes first
  because only it still finds the worktree's memories.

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

Carried out by `smith-serena/scripts/tests/link-worktree-memories.test.sh`,
case "non-empty worktree folder is left alone with a warning". SR-1 to SR-3
are text requirements, checked by the `grep` commands under Proof in
[plan.md](plan.md).
