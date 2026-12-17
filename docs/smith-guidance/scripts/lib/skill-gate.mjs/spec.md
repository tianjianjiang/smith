# Spec: skill-gate.mjs core

> The why is in `intent.md`. The code is `smith-guidance/scripts/lib/skill-gate.mjs`; the tests are the
> unchanged `tests/smith-ctx-claude/scripts/skill-load-gate.sh` and the pi test of the extension named in
> `intent.md`.

## §verdict

**EARS**: When the module is given the command or call it judges, it shall
return `{ decision: "deny", reason, summary }`, `{ decision: "ask", reason }` for a command wrapped too deeply to scan, or `null`.

**GWT**:
- Given `git commit -m x` with an empty set of loaded skills
- When `judgeSkillGate` runs with the table and the harness name
- Then it returns `deny` whose reason says `git commit is governed by @smith-git`.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as
before the move.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/skill-load-gate.sh`, unchanged, and a capture of the hook on a fixed list of
  inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-guidance/scripts/lib/skill-gate.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR`
  and `CLAUDE_PROJECT_DIR`.
