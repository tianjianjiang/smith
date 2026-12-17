# Spec: volatile-artifact-guard for pi

> The why is in `intent.md`; the decisions are in `adr/` where there is one. The code is
> `smith-ctx-pi/scripts/volatile-artifact-guard.mjs`; the test is `tests/smith-ctx-pi/scripts/volatile-artifact-guard.sh`. The core is `smith-removal/scripts/lib/volatile-paths.mjs`.

## §speak

**EARS**: When files written under `/tmp`, `/private/tmp` or the Downloads folder in the session is found at `agent_before_settle`, the extension shall tell it as the core and the adapter word it.

**GWT**:
- Given a branch with a `write` to `/tmp/a.txt`
- When the handler runs
- Then one notice lists the file and says that it is deleted without warning; nothing continues; the same list is not said twice.

## §spared

**EARS**: While there is nothing to tell, the extension shall return nothing and show nothing.

**GWT**:
- Given durable paths, reads, a session without a UI
- When the handler runs for each
- Then nothing is returned or shown.

## §independent

**EARS**: The extension and the core shall name no Claude Code folder, file, variable or command.

**GWT**:
- Given `smith-ctx-pi/scripts/volatile-artifact-guard.mjs` and `smith-removal/scripts/lib/volatile-paths.mjs`
- When the test reads them
- Then neither holds `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR` nor `CLAUDE_PROJECT_DIR`.

## §loads

**EARS**: Pi's own loader shall load the extension and find a `agent_before_settle` handler.

**GWT**:
- Given the extension named by its absolute path and a scratch agent folder
- When `tools/test/helpers/pi-loader.sh` runs with the event name
- Then it reports no error; it skips when no pi is on `PATH`.
