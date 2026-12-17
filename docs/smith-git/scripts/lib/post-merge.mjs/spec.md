# Spec: post-merge.mjs core

> The why is in `intent.md`. The code is `smith-git/scripts/lib/post-merge.mjs`; the tests are the unchanged
> `tests/smith-git/scripts/hooks/post-merge-pull-reminder.sh` and the pi test of `smith-ctx-pi/scripts/post-merge-pull-reminder.mjs`.

## §decision

**EARS**: When the module is given what it judges, it shall return `{ message }` or `null`.

**GWT**:
- Given the command `gh pr merge 5 --squash`
- When `judgePostMerge` runs with no harness sentence
- Then it returns a message that starts `post-merge-pull-reminder: a `gh pr merge` just ran.`.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as before the move.

**GWT**:
- Given `tests/smith-git/scripts/hooks/post-merge-pull-reminder.sh`, unchanged, and a capture of the hook on a fixed list of inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-git/scripts/lib/post-merge.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR` and `CLAUDE_PROJECT_DIR`.
