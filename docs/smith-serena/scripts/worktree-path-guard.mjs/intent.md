# Intent: worktree-path-guard and worktrees that are gone

## Problem

`smith-serena/scripts/worktree-path-guard.mjs` blocks a Serena call that
would edit the primary checkout while the session works in a worktree, and
names a corrected `relative_path`. When the path points into a worktree under
`.claude/worktrees/` whose directory is gone, the corrected path it names
does not exist either, so the model is sent to a path that fails.

## Proposed outcome

For such a path the block names no corrected path and sends the model to the
built-in Edit/Write with absolute paths inside the session's checkout, as the
guard already does for an unreachable checkout.

## Affected users and systems

Sessions that run Serena with `--project-from-cwd` inside a worktree, and the
hook `smith-serena/scripts/worktree-path-guard.mjs` with its test
`tests/smith-serena/scripts/worktree-path-guard.sh`.

## Constraints

The guard stays fail-open on uncertainty. Calls that reach a live worktree
behave as before.

## Open questions

None.

## Out of scope

- The unreachable-checkout branch: it already blocks writes and sends the
  model to the built-in Edit/Write (`worktree-path-guard.mjs`, header and the
  `!reachable` branch).
- Worktrees kept elsewhere than under `.claude/worktrees/`: the guard cannot
  tell them from an ordinary missing path.

## 2026-12-10: a path with edge whitespace is blocked, not corrected

### Problem

For a `relative_path` with a leading space, the guard judged the text as given
and then added the session's prefix to it, so the block suggested a doubled
path such as `.claude/worktrees/one/ .claude/worktrees/one/src/alpha.md`.
Trimming the path before judging was tried and is wrong: Serena does not trim
`relative_path`; its path tools join the raw string to the project root
(`serena/project.py` `validate_relative_path` and `serena/tools/file_tools.py`
of Serena 2.1.1.dev0). With root `/repo`, ` /../src/new.md` lands at
`/repo/src/new.md`, but trimmed it is `/src/new.md`, outside the root, so the
guard would let a write into the primary checkout pass.

### Proposed outcome

The guard keeps judging `relative_path` as given. When the path has whitespace
at either edge and the guard would act on the call, it blocks with a reason that
names the exact string in quotes and asks for the call again without the edge
whitespace. It builds no prefixed suggestion from such a path, so the doubled
path cannot occur. A call with no checkout mismatch passes as before.

### Affected users and systems

Sessions that run Serena inside a worktree, `worktree-path-guard.mjs`,
`smith-serena/references/HOOKS.md`, and
`tests/smith-serena/scripts/worktree-path-guard.sh`.

### Constraints

The guard stays fail-open on uncertainty. Paths without edge whitespace behave
as before. The reading of the path is Serena's, not the guard's.

### Open questions

None.

### Out of scope

The glob parameters, which the guard already trims and prefixes.
