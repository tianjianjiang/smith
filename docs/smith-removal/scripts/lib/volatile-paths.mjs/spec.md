# Spec: volatile-paths.mjs core

> The why is in `intent.md`. The code is `smith-removal/scripts/lib/volatile-paths.mjs`; the tests are the unchanged
> `tests/smith-ctx-claude/scripts/volatile-artifact-guard.sh` and the pi test of `smith-ctx-pi/scripts/volatile-artifact-guard.mjs`.

## §decision

**EARS**: When the module is given what it judges, it shall return targets added to a set, and `volatileMessage` for the text.

**GWT**:
- Given a write of `/tmp/a.txt`
- When `collectVolatileWrite` runs with the default prefixes
- Then the set holds `/tmp/a.txt`.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as before the move.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/volatile-artifact-guard.sh`, unchanged, and a capture of the hook on a fixed list of inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-removal/scripts/lib/volatile-paths.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR` and `CLAUDE_PROJECT_DIR`.
