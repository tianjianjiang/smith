# Spec: gh-stack.mjs core

> The why is in `intent.md`. The code is `smith-gh-pr/scripts/lib/gh-stack.mjs`; the tests are the
> unchanged `tests/smith-ctx-claude/scripts/gh-stack-guard.sh` and the pi test of the extension named in
> `intent.md`.

## §verdict

**EARS**: When the module is given the command or call it judges, it shall
return `{ decision: "ask", reason }` for a hand-rolled rebase, `{ decision: "advise", message }` for a non-default `--base`, or `null`.

**GWT**:
- Given `git rebase --onto main feat/a feat/b` while `gh extension list` names `gh-stack`
- When `judgeStackCommand` runs with the working directory
- Then it returns `ask` whose reason says the command hand-rolls a stacked-PR rebase.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as
before the move.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/gh-stack-guard.sh`, unchanged, and a capture of the hook on a fixed list of
  inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-gh-pr/scripts/lib/gh-stack.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR`
  and `CLAUDE_PROJECT_DIR`.
