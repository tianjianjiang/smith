# Spec: attribution-check.mjs core

> The why is in `intent.md`. The code is `smith-style/scripts/lib/attribution-check.mjs`; the tests are the
> unchanged `tests/smith-ctx-claude/scripts/attribution-guard.sh` and the pi test of the extension named in
> `intent.md`.

## §verdict

**EARS**: When the module is given the command or call it judges, it shall
return `{ decision: "deny", reason, summary }` or `null` (`judgeAttributionTool` does the same for a tool that posts text).

**GWT**:
- Given `git commit -F` a draft file without the line
- When `judgeAttributionCommand` runs with a function that gives the expected attribution
- Then it returns `deny` whose reason names the line the session needs.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as
before the move.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/attribution-guard.sh`, unchanged, and a capture of the hook on a fixed list of
  inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-style/scripts/lib/attribution-check.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR`
  and `CLAUDE_PROJECT_DIR`.
