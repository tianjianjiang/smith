# Spec: amend-shared.mjs core

> The why is in `intent.md`. The code is `smith-git/scripts/lib/amend-shared.mjs`; the tests are the
> unchanged `tests/smith-ctx-claude/scripts/amend-shared-commit-guard.sh` and the pi test of the extension named in
> `intent.md`.

## §verdict

**EARS**: When the module is given the command or call it judges, it shall
return `{ decision: "ask", reason }` or `null`.

**GWT**:
- Given `git commit --amend --no-edit` in a repository where two branches point at HEAD
- When `judgeAmend` runs with the working directory
- Then it returns `ask` whose reason names the other branch.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as
before the move.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/amend-shared-commit-guard.sh`, unchanged, and a capture of the hook on a fixed list of
  inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-git/scripts/lib/amend-shared.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR`
  and `CLAUDE_PROJECT_DIR`.
