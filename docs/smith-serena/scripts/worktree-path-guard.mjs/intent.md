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

## 2026-12-10: a path with spaces is trimmed once

### Problem

For a `relative_path` with a leading space, the guard judges the untrimmed
text and then adds the session's prefix to it, so the block suggests a doubled
path such as `.claude/worktrees/one/ .claude/worktrees/one/src/alpha.md`,
although the trimmed path already names the live worktree and needs no block.
The test of the guard asserted that behaviour ("a path is judged as given,
not trimmed").

### Proposed outcome

The guard trims the path once, then judges and prefixes the trimmed value. A
path that already names a live checkout passes after trimming; a path that
does not gets a correction without stray spaces.

### Affected users and systems

Sessions that run Serena inside a worktree, `worktree-path-guard.mjs`, and
`tests/smith-serena/scripts/worktree-path-guard.sh`.

### Constraints

The guard stays fail-open on uncertainty. Paths without surrounding spaces
behave as before.

### Open questions

None.

### Out of scope

The glob parameters, which the guard already trims.
