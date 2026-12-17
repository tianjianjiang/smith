# Spec: personal-data.mjs core

> The why is in `intent.md`. The code is `smith-guidance/scripts/lib/personal-data.mjs`; the tests are the
> unchanged `tests/smith-ctx-claude/scripts/personal-data-guard.sh` and the pi test of the extension named in
> `intent.md`.

## §verdict

**EARS**: When the module is given the command or call it judges, it shall
return `{ decision: "deny", reason, summary }`, `{ decision: "advise", message }` when some protection is not in force, or `null`.

**GWT**:
- Given a tool input holding the string that `git config user.email` gives
- When `judgePersonalData` runs with the working directory, no configuration file and a source note
- Then it returns `deny` whose reason ends with the source note.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as
before the move.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/personal-data-guard.sh`, unchanged, and a capture of the hook on a fixed list of
  inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-guidance/scripts/lib/personal-data.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR`
  and `CLAUDE_PROJECT_DIR`.
