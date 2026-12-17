# Spec: coderabbit-status.mjs core

> The why is in `intent.md`. The code is `smith-gh-pr/scripts/lib/coderabbit-status.mjs`; the tests are the unchanged
> `tests/smith-ctx-claude/scripts/coderabbit-status-check.sh` and the pi test of `smith-ctx-pi/scripts/coderabbit-status-check.mjs`.

## §decision

**EARS**: When the module is given what it judges, it shall return `{ message }` or `null`.

**GWT**:
- Given the command `coderabbit review --agent`
- When `judgeCoderabbitStatus` runs
- Then it returns the advisory that names `review_completed` and `reviewedFiles`.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as before the move.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/coderabbit-status-check.sh`, unchanged, and a capture of the hook on a fixed list of inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-gh-pr/scripts/lib/coderabbit-status.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR` and `CLAUDE_PROJECT_DIR`.
