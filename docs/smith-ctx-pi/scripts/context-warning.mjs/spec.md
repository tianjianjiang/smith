# Spec: context-warning for pi

> The why is in `intent.md`; the decisions are in `adr/` where there is one. The code is
> `smith-ctx-pi/scripts/context-warning.mjs`; the test is `tests/smith-ctx-pi/scripts/context-warning.sh`. The core is `smith-ctx/scripts/lib/context-warning.mjs`.

## §speak

**EARS**: When a context usage of the session at or over the warning percentage is found at `before_agent_start`, the extension shall tell it as the core and the adapter word it.

**GWT**:
- Given a usage of 57 percent before a user prompt
- When the handler runs
- Then the handler returns a message `Context at 57% (warning). Recommend: /compact (summarize) or /new (fresh session).` with custom type `context-warning`, shown to the user.

## §spared

**EARS**: While there is nothing to tell, the extension shall return nothing and show nothing.

**GWT**:
- Given a usage below 50 percent, an unknown usage, a run started by a custom message, and the same band a second time
- When the handler runs for each
- Then nothing is returned or shown.

## §independent

**EARS**: The extension and the core shall name no Claude Code folder, file, variable or command.

**GWT**:
- Given `smith-ctx-pi/scripts/context-warning.mjs` and `smith-ctx/scripts/lib/context-warning.mjs`
- When the test reads them
- Then neither holds `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR` nor `CLAUDE_PROJECT_DIR`.

## §loads

**EARS**: Pi's own loader shall load the extension and find a `before_agent_start` handler.

**GWT**:
- Given the extension named by its absolute path and a scratch agent folder
- When `tools/test/helpers/pi-loader.sh` runs with the event name
- Then it reports no error; it skips when no pi is on `PATH`.
