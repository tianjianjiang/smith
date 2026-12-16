# Spec: branch-rename.mjs core

> The why is in `intent.md`. The code is `smith-git/scripts/lib/branch-rename.mjs`; the tests are the
> unchanged `tests/smith-ctx-claude/scripts/branch-rename-open-pr.sh` and the pi test of the extension named in
> `intent.md`.

## §verdict

**EARS**: When the module is given the command or call it judges, it shall
return `{ decision: "deny", reason, summary }`, `{ decision: "ask", reason }` when the state cannot be verified, or `null`.

**GWT**:
- Given `git branch -m feat/new-name` in a repository whose `gh` answers with an open pull request
- When `judgeBranchRename` runs with the working directory
- Then it returns `deny` whose reason says the rename would CLOSE the pull request.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as
before the move.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/branch-rename-open-pr.sh`, unchanged, and a capture of the hook on a fixed list of
  inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-git/scripts/lib/branch-rename.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR`
  and `CLAUDE_PROJECT_DIR`.
