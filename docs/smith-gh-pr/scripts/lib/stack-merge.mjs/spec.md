# Spec: stack-merge.mjs core

> The why is in `intent.md`. The code is `smith-gh-pr/scripts/lib/stack-merge.mjs`; the tests are the
> unchanged `tests/smith-ctx-claude/scripts/stack-merge-guard.sh` and the pi test of the extension named in
> `intent.md`.

## §verdict

**EARS**: When the module is given the command or call it judges, it shall
return `{ decision: "ask", reason }` or `null`.

**GWT**:
- Given `gh pr merge 5 --squash --delete-branch` where `gh` reports an open pull request based on the head branch
- When `judgeStackMerge` runs with the working directory
- Then it returns `ask` whose reason names the branch and the pull request.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as
before the move.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/stack-merge-guard.sh`, unchanged, and a capture of the hook on a fixed list of
  inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-gh-pr/scripts/lib/stack-merge.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR`
  and `CLAUDE_PROJECT_DIR`.
