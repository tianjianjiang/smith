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

## erase-guard

**erase-guard** (`smith-ctx-pi/scripts/erase-guard.mjs`) is the pi adapter
of the neutral core `smith-removal/scripts/lib/erasing-commands.mjs`, which
the Claude Code hook `smith-ctx-claude/scripts/erase-guard.mjs` also uses.
Its `tool_call` handler judges the command of each `bash` call and, for a
command that erases files, returns `{ block: true, reason }` with the core's
reason, which names a move into a scratch folder or `/usr/bin/trash`. The
list of what counts as erasing is in `smith-ctx-claude/references/HOOKS.md`,
"erase-guard".

Decision per `bash` call:

- the command erases nothing, or the call is another tool: no block, no
  notice
- the command erases: block, in every mode; with `ctx.hasUI` true one
  `ctx.ui.notify` line `erase-guard blocked: «what»` at level `warning` also
  shows; no dialog is opened, since the rule makes the move the way, not a
  yes
- the handler fails: block, with a reason that starts `erase-guard: the guard
  failed` and holds the first line of the error

**Recovery when a guard misfires.** A handler that throws blocks the call
(pi's default for `tool_call`), so a bug in a guard can block every call it
matches. Edit the `extensions` entry out of the user-level settings and run
`/reload`, or start pi with `pi -ne` (no extensions), then repair the file.

**Install**: as for external-write-guard, name the file by its absolute path
in the `extensions` entry of the user-level pi settings, or use `pi -e
«absolute path»`. The file imports sibling skill folders by relative path, so
it stays in this checkout. Each guard of this skill is its own file and its
own settings entry.

**A guard that fails to load is skipped.** Pi collects a load error as a
warning and continues with the other extensions
(https://github.com/earendil-works/pi/blob/867444aa64f64a5dd69efe74a620530fa5fd37ea/packages/coding-agent/src/core/extensions/loader.ts,
around line 736), so a broken file leaves its guard off without stopping
pi. The test of each extension of this skill (`tests/smith-ctx-pi/scripts/`)
loads it with pi's own loader (`discoverAndLoadExtensions`, with a scratch
folder as the agent folder, through `tools/test/helpers/pi-loader.sh`) and
fails when pi does not load it or it registers no `tool_call` handler; the
check is skipped only when no `pi` is on `PATH`. It resolves the package of
pi's managed install layout (`install/current-version` next to the launcher);
when pi is on `PATH` and that package is not found, the test fails with
"layout not supported" instead of skipping. After a pi upgrade, run the tests
again.

**Verify** it fires: in a pi chat ask the agent to remove a disposable scratch
file with `rm`; confirm the call is blocked and the reason names
`/usr/bin/trash`.

## What this does not cover

A guard sees the calls that pass through pi's `tool_call` event of the
built-in tools and the tools registered in pi. It does not see:

- a command the user types with `!` or `!!` (the `user_bash` event is a
  different event that these guards do not handle)
- a command that another extension runs with `pi.exec`
- a session started with `pi -ne` (no extensions), where no guard is loaded
- a tool of another name than the one the guard matches (the built-in shell
  tool is `bash`); a renamed tool leaves its calls unmatched

A guard judges the command it receives. When more than one extension handles
`tool_call`, pi runs the handlers in load order, and a change that a later
handler makes to `event.input` is run without a new check: pi documents that
mutations of the input affect the tool and that no re-validation follows
(https://github.com/earendil-works/pi/blob/867444aa64f64a5dd69efe74a620530fa5fd37ea/packages/coding-agent/docs/extensions.md#L984-L986).
An extension that rewrites `event.input.command` therefore has to load before
the guards, or not be installed.
