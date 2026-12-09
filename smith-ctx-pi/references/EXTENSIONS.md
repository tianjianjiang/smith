# Extensions — smith-ctx-pi

Scope: the pi extensions whose scripts live under `smith-ctx-pi/scripts/`.

## external-write-guard

**external-write-guard** (`smith-ctx-pi/scripts/external-write-guard.mjs`)
is the pi adapter of the neutral core under `smith-guidance/scripts/lib/`
(`external-write.mjs`, `write-preview.mjs`). Its `tool_call` handler
classifies each call; for a call that is an external write it shows
`ctx.ui.confirm` with the payload preview and lets the call run only on a
yes. The yes is taken in pi's own dialog at the moment of the write, so no
session history is read and a message of another agent never counts.

Decision per matched call:

- `ctx.hasUI` false (print or JSON mode): block, no dialog exists
- the user confirms: the call runs
- the user cancels, the dialog times out, or the handler fails: block

The preview is the text of the core: the subject, a line `Not fully
checked: «cause»` when the payload cannot be read in full, one line per
target, action and text, and the exact call as one `Call:` line. A text is
never cut. The mechanics are in `smith-ctx-claude/references/HOOKS.md`,
"external-write-guard", where the same core serves the Claude Code hook.

**Matched calls.** The tool `bash` with a `gh` write (the same commands as
the Claude Code hook), and the MCP tools the core lists. Pi names an MCP tool
`mcp__«server»__«tool»` after the server name the user chose; the core
matches a write tool by its tool part whatever the server is named. The reply
`fixed in «SHA»` to a bot-only thread is not exempted: pi passes no
typed-command check, so it goes through the dialog.

**Install** (not done by this repository; it edits no file of the user's pi
configuration): pi discovers only `*.ts`, `*.js` and `index` or manifest
entries in its extensions folders, so a `.mjs` file placed there is not
loaded. Name the file by its absolute path in the `extensions` entry of the
user-level pi settings, or load it for one run with `pi -e «absolute path»`.
A path named that way loads whatever its suffix (checked with pi's own
loader in a scratch folder: the file loaded, registered `tool_call`, and
blocked a declined `gh pr comment`). Name the file in place, in this
checkout: it imports the sibling skill folders `smith-guidance` and
`smith-git` by relative path, so a copy elsewhere would not run. Use the
user-level settings, not a project's, since pi reads a project's settings
only after the project is trusted and an untrusted project would run without
the guard.

**Verify** it fires: in a pi chat ask the agent to run `gh pr comment «n»
--body test` against a scratch pull request; confirm a dialog shows the
text, then cancel it and confirm the command did not run.
