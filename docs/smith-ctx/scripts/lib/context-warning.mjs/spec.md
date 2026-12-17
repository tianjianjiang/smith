# Spec: context-warning.mjs core

> The why is in `intent.md`. The code is `smith-ctx/scripts/lib/context-warning.mjs`; the tests are the unchanged
> `tests/smith-ctx-claude/scripts/context-warning.sh` and the pi test of `smith-ctx-pi/scripts/context-warning.mjs`.

## §decision

**EARS**: When the module is given what it judges, it shall return one of `none`, `warning-compact`, `warning-compact-or-new` and `critical`.

**GWT**:
- Given a usage of 57 percent
- When `contextBand` runs
- Then it returns `warning-compact-or-new`.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as before the move.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/context-warning.sh`, unchanged, and a capture of the hook on a fixed list of inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-ctx/scripts/lib/context-warning.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR` and `CLAUDE_PROJECT_DIR`.
