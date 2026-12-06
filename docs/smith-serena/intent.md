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
