# Spec: worktree-path-guard and worktrees that are gone

Authoritative code: `smith-serena/scripts/worktree-path-guard.mjs`. Test:
`tests/smith-serena/scripts/worktree-path-guard.sh`.

## WG-1 Path into a gone worktree

When a Serena call names a path under `.claude/worktrees/` of Serena's root
that lies in no live checkout, the guard shall block it without naming a
corrected `relative_path` and shall point to the built-in Edit/Write with
absolute paths inside the session's checkout.

- Given a registered worktree whose directory has been moved away, and a
  session in another worktree of the same repository
- When `replace_content` is called with `relative_path`
  `.claude/worktrees/gone/src/alpha.md`
- Then the hook exits 2, stderr names the built-in Edit/Write, and stderr
  holds no `relative_path="`.

## WG-2 Other paths keep their correction

When the path lies in no live checkout and not under `.claude/worktrees/`, the
guard shall name the corrected path as before.

- Given the same session and a call with `relative_path` `src/alpha.md`
- When the hook runs
- Then it exits 2 and stderr names `relative_path="` with the session prefix.

## WG-3 Edge whitespace blocks without a suggestion

When `relative_path` has leading or trailing whitespace, resolves inside the
checkout Serena is rooted in and the call has a checkout mismatch, the guard
shall block it, name the exact string in quotes, ask for the call again
without the edge whitespace and give no corrected `relative_path`.

- Given a session in a worktree `.claude/worktrees/one` and Serena rooted in
  the primary checkout
- When `replace_content` is called with `relative_path`
  ` .claude/worktrees/one/src/alpha.md`, ` src/alpha.md`, `src/alpha.md ` or
  ` /../src/alpha.md`
- Then the hook exits 2, stderr holds the string in quotes and the words
  `without the edge whitespace`, and stderr holds no `relative_path="`.

- Given the same session
- When `relative_path` is `/tmp/elsewhere.md ` (absolute, outside Serena's
  root), or the call has no checkout mismatch
- Then the hook exits 0 and prints nothing.
