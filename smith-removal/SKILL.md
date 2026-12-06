---
name: smith-removal
description: Irreversible and shared-state actions. Use for anything that cannot be rebuilt, before erasing or overwriting it, such as uncommitted or untracked work; for shared state, before changing it, such as a remote or default branch, a pull request merge, a deployment, permissions or shared infrastructure; for a standing authorization of such an action, such as an allow rule, alias or script; for a guard that blocks one; and for Chesterton's fence, before removing code, configuration or a rule.
---

# Removal

**Scope:** Actions that cannot be undone and changes to shared state: how
an erase, overwrite or truncation is done, when to ask first, standing
authorizations, guards, and removing code
**Prerequisites:** @smith-guidance/SKILL.md

## Rule

- Make every operation undoable: move a file or send it to the system
  Trash (on macOS, `/usr/bin/trash`), never erase it, in commands,
  scripts, hooks and tests alike. Judge an operation by whether it can be
  undone, not by its command's name: it is undoable when what it erases
  can be rebuilt from a source that survives it, such as an empty folder
  (`rmdir`), a container rebuilt from its image, or a branch whose commits
  a squash merge already holds; a file whose content exists nowhere else
  still goes to a move or the Trash

## Ask first

- Ask before any destructive or hard-to-reverse action: deleting or
  overwriting files, data, records or branches, a bare `--force` push,
  any push to a shared or default branch, or changing a shared system's
  state
- A standing authorization covers only what the session created, with no
  wildcard or shared prefix such as `feat/*`; shared state, default
  branch, PR merge and `git worktree prune`, gets none and is asked each
  time

## Guards

- A guard is never bypassed, and bypassing one is never proposed, before
  or after it blocks
- Let git hooks run: skip `--no-verify`

## Removing code

- Before removing something, state its purpose and why that purpose no
  longer holds (Chesterton's fence)

## Limits

- Being undoable decides how an erase is done, not whether to ask
  before it: "Ask first" above still applies
- Scope: local files, folders, branches and worktrees. A push or a sent
  message is an external write, governed by smith-guidance's External
  writes section
- Overwriting or truncating a file erases its old content: move the file
  aside first when that content exists nowhere else
- A move must not overwrite: check that the target does not exist, or use
  `mv -n`
- `/usr/bin/trash` exists on macOS 15 and later; elsewhere, move into a
  scratch folder made with `mktemp -d`
- A squash merge keeps a branch's changes, not its commits: compare the
  branch's diff with the squash commit before deleting the branch
- A container is rebuildable from its image only when it keeps no state
  of its own
- `rmdir` is undoable only for an empty folder

## Enforcement

- The erase-guard PreToolUse hook, `smith-ctx-claude/scripts/erase-guard.mjs`,
  denies `rm`, `unlink`, `shred`, `find -delete`, `git clean -f`,
  `git rm -f` and `claude rm` with `--discard-unpushed` or
  `--force-remove-worktree` in a Bash command and names the move or
  `/usr/bin/trash` in its reason. It judges the command's name, since a
  command cannot show whether what it erases exists elsewhere; its limits
  are in `smith-ctx-claude/references/HOOKS.md` "erase-guard"
- `smith-ctx-claude/scripts/tests/erasing-calls.test.sh` fails on any
  erasing call in a tracked script that
  `smith-ctx-claude/scripts/tests/erasing-calls.allowlist` does not cover.
  Each allowlist entry marks its line `mention` (text, not a call) or
  `rebuildable` (undoable under the rule above) and says why

## Related

- @smith-guidance/SKILL.md - Safety Rules and External writes
- `@smith-worktree/SKILL.md` - Removing a worktree and its branch after a
  squash merge

## Before You Finish

- Every erase is a move, a move to the Trash, or rebuildable from a
  surviving source
- No move lands on an existing file
- A new erasing call in a tracked script has an allowlist entry, or is
  converted to a move
