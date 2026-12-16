# Spec: erase-guard for pi

> The why is in `intent.md`; the decisions are in `adr/`. The code is
> `smith-ctx-pi/scripts/erase-guard.mjs`; the tests are
> `tests/smith-ctx-pi/scripts/erase-guard.sh`, which sources
> `tools/test/helpers/pi-loader.sh`. The core is
> `smith-removal/scripts/lib/erasing-commands.mjs`. Pi's `tool_call` event
> can block with `{ block: true, reason }`
> (https://github.com/earendil-works/pi/blob/867444aa64f64a5dd69efe74a620530fa5fd37ea/packages/coding-agent/docs/extensions.md,
> lines 975 and 987).

## §block

**EARS**: When a `tool_call` of the tool `bash` holds a command that the core
judges as erasing, the extension shall return `block` with the core's reason.

**GWT**:
- Given the event `{ toolName: "bash", input: { command: "rm -rf build" } }`
- When the handler runs
- Then it returns `block` true and a reason that starts with
  `erase-guard: rm erases files` and names `/usr/bin/trash`.

## §without-dialog

**EARS**: The extension shall block an erasing command whether or not
`ctx.hasUI` is true, and shall not open a dialog.

**GWT**:
- Given the same event with `hasUI` true and with `hasUI` false
- When the handler runs
- Then both return `block`, and no `confirm` was called.

## §notify

**EARS**: While `ctx.hasUI` is true and a call is blocked, the extension
shall show one `ctx.ui.notify` line, `erase-guard blocked: «erasures»`, with
level `warning`.

**GWT**:
- Given `git reset --hard` and `hasUI` true
- When the handler runs
- Then `notify` received `erase-guard blocked: git reset --hard` and
  `warning`; with `hasUI` false `notify` was not called.

## §spared

**EARS**: While a call is not an erasing `bash` command, the extension shall
neither block nor notify.

**GWT**:
- Given `ls -la`, `git status`, `rmdir empty`, a `read` call, and a `bash`
  call whose command is missing
- When the handler runs for each
- Then none is blocked and none notifies.

## §fails-closed

**EARS**: When the handler fails, the extension shall block, and the reason
shall name the guard and the first line of the error.

**GWT**:
- Given a context whose `ui.notify` throws, with an erasing command
- When the handler runs
- Then it still returns `block`; and given a core that throws, the reason
  starts with `erase-guard: the guard failed`.

## §independent

**EARS**: The extension and the core shall name no Claude Code folder, file
or variable, and run no Claude Code hook.

**GWT**:
- Given `smith-ctx-pi/scripts/erase-guard.mjs` and the core file
- When the test reads them
- Then neither holds `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR` nor
  `CLAUDE_PROJECT_DIR`.

## §loads

**EARS**: Pi's own loader shall load the extension and find a `tool_call`
handler registered.

**GWT**:
- Given a scratch folder as the agent directory and the extension named by
  its absolute path
- When pi's `discoverAndLoadExtensions` runs
- Then it reports no error and the handlers include `tool_call`; the test
  skips when no pi is on `PATH` and fails when pi is on `PATH` but its
  package is not found.
