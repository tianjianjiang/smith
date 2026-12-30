# Spec: personal-data-guard for pi

> The why is in `intent.md`. The code is `smith-ctx-pi/scripts/personal-data-guard.mjs`; the test is `tests/smith-ctx-pi/scripts/personal-data-guard.sh`.
> The core is `smith-guidance/scripts/lib/personal-data.mjs`; the frame is `smith-ctx-pi/scripts/lib/guard.mjs`.

## §block

**EARS**: When a `tool_call` of every tool is a tool call whose input spells out a string of the user's protected personal data, the extension shall
return `block` with the core's reason.

**GWT**:
- Given a `bash` call whose command holds the git email of `ctx.cwd`
- When the handler runs
- Then it returns `block` with a reason that ends `Source: smith-ctx-pi/references/EXTENSIONS.md, personal-data-guard.`.

## §notify

**EARS**: While `ctx.hasUI` is true and a call is blocked, the extension shall
show one `ctx.ui.notify` line, `personal-data-guard blocked: «what»`, with level
`warning`, and shall not when `ctx.hasUI` is false.

**GWT**:
- Given a blocked call and `hasUI` true, then false
- When the handler runs
- Then `notify` holds the line once, then not at all.

## §spared

**EARS**: While a call is none of the above, the extension shall neither block
nor show a dialog.

**GWT**:
- Given a clean call, and a call while the configuration file cannot be read (it runs and notifies once)
- When the handler runs for each
- Then none is blocked and no dialog is shown.

## §fails-closed

**EARS**: When the handler or the dialog fails, the extension shall block, and
the reason shall name the guard and the first line of the error.

**GWT**:
- Given a failing event or a dialog that throws
- When the handler runs
- Then it returns `block` with a reason that starts `personal-data-guard: the guard failed`.

## §independent

**EARS**: The extension and the core shall name no Claude Code folder, file or
variable.

**GWT**:
- Given `smith-ctx-pi/scripts/personal-data-guard.mjs` and `smith-guidance/scripts/lib/personal-data.mjs`
- When the test reads them
- Then neither holds `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR` nor
  `CLAUDE_PROJECT_DIR`.

## §loads

**EARS**: Pi's own loader shall load the extension and find a `tool_call`
handler.

**GWT**:
- Given the extension named by its absolute path and a scratch agent folder
- When `tools/test/helpers/pi-loader.sh` runs
- Then it reports no error; it skips when no pi is on `PATH`.

## 2026-12-30: the public signature may be written to a file

`§block` does not cover the public signature (`docs/smith-guidance/scripts/lib/personal-data.mjs/intent.md#public-signature-v0.1.0-sha256-c3e24d09f16b39fde18500f9c016436dfcc922082b9197dfc837955fb781cdfb`) in the text that pi's `write` or `edit` writes to a file: the core judges the call as `§public-signature` in `docs/smith-guidance/scripts/lib/personal-data.mjs/spec.md` says. For these two tools the extension gives the core the key of the written text, `content` for `write` and `newText` for `edit`. Every other call is judged as before.

**GWT**:
- Given a `ctx.cwd` whose git identity is a public signature
- When `write` or `edit` writes text that holds the signature, or the signature stands in a `bash` command, a URL or the old text of an edit
- Then the first call is not blocked, and the others are.
