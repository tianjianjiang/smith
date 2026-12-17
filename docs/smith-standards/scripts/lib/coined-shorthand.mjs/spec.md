# Spec: coined-shorthand.mjs core

> The why is in `intent.md`. The code is `smith-standards/scripts/lib/coined-shorthand.mjs`; the tests are the unchanged
> `tests/smith-ctx-claude/scripts/coined-shorthand-lint.sh` and the pi test of `smith-ctx-pi/scripts/coined-shorthand-lint.mjs`.

## §decision

**EARS**: When the module is given what it judges, it shall return `{ message }` or `null`.

**GWT**:
- Given the text `use T1 and T2 here`
- When `judgeCoinedShorthand` runs with the default configuration
- Then it returns a message that names `T1, T2`.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as before the move.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/coined-shorthand-lint.sh`, unchanged, and a capture of the hook on a fixed list of inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-standards/scripts/lib/coined-shorthand.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR` and `CLAUDE_PROJECT_DIR`.
