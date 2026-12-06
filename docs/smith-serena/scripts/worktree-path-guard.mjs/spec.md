# Spec: worktree-path-guard and worktrees that are gone

Authoritative code: `smith-serena/scripts/worktree-path-guard.mjs`. Test:
`smith-serena/scripts/tests/worktree-path-guard.test.sh`.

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
