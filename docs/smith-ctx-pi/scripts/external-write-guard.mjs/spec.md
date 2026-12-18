# Spec: external-write-guard for pi

> The why is in `intent.md`; the decision is in `adr/`. The code is
> `smith-ctx-pi/scripts/external-write-guard.mjs`; the test is
> `tests/smith-ctx-pi/scripts/external-write-guard.sh`. The core is
> `smith-guidance/scripts/lib/external-write.mjs`.

## §dialog

**EARS**: When a `tool_call` is an external write and a dialog is available,
the extension shall show `ctx.ui.confirm` with the preview of the payload,
and shall let the call run only when the answer is yes.

**GWT**:
- Given the `bash` call `gh pr comment 7 --body "Weekly summary"`
- When the handler runs and the dialog answers yes
- Then the dialog holds `Text: Weekly summary`, `Target: '7'` and a `Call:`
  line, and the handler returns no block.

## §declined

**EARS**: When the user cancels the dialog, or the dialog times out, the
extension shall block the call.

**GWT**:
- Given the same call and a dialog that answers no
- When the handler runs
- Then it returns `block` with a reason that says the user did not approve.

## §no-ui

**EARS**: While `ctx.hasUI` is false, the extension shall block an external
write without trying a dialog.

**GWT**:
- Given the same call and `hasUI` false
- When the handler runs
- Then it returns `block`, and no dialog was shown.

## §fail-closed

**EARS**: When the dialog or the classification fails, the extension shall
block the call.

**GWT**:
- Given a dialog that throws
- When the handler runs
- Then it returns `block`.

## §spared

**EARS**: While a call is not an external write, the extension shall neither
show a dialog nor block.

**GWT**:
- Given `gh pr view 7`, `ls -la`, a `read` call and an MCP read
- When the handler runs for each
- Then none is blocked and no dialog is shown.

## §covered

**EARS**: The extension shall treat as external writes the same calls as the
Claude Code adapter: a write behind a wrapper, a write it cannot read fully
(shown with the cause), an MCP write of the core's list whatever the server is named (a pi-style
name included), and the reply
`fixed in «SHA»`, which has no exemption here.

**GWT**:
- Given `timeout 5 gh pr comment 9 --body "Never shown text"`, a shell that
  reads its commands from standard input, an MCP page update and a
  `fixed in` reply
- When the handler runs for each
- Then each shows a dialog, and the second says `Not fully checked`.

## §no-claude-member

**EARS**: The extension shall name no file of `smith-ctx-claude`.

**GWT**:
- Given the extension file
- When the test reads it
- Then it holds no `smith-ctx-claude`.

## §coordinator (2026-12-18)

**EARS**: When a `tool_call` is an external write and the session is an Orca
worker, the extension shall send the question, with the same preview as the
dialog, to the coordinator as specified in
`lib/coordinator-ask.mjs/spec.md`, open no dialog, let the call run only on
`approve once`, and otherwise block with `External write '«subject»' was not
run: «cause».`

**GWT**:
- Given the `bash` call `gh pr comment 7 --body "Weekly summary"`, a worker session with a UI and the answer `approve once`
- When the handler runs
- Then the question holds `Text: Weekly summary`, the call runs, and no dialog opened; with the answer `decline` the handler returns `block` and the reason holds `the coordinator did not approve it`.
