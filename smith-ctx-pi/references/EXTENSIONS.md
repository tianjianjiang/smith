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

- a `gh api` write of pull request text for which a `gh` command is declared:
  block with a reason that names the command, with or without a dialog
  (the endpoints are listed in `smith-ctx-claude/references/HOOKS.md`)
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

## Git guards

Six extensions guard git and pull request commands and file edits. Each is the
pi adapter of a neutral core and the pi counterpart of a Claude Code hook
(`smith-ctx-claude/references/HOOKS.md`, `smith-git/references/HOOKS.md`),
and each is its own file with its own settings entry. They share
`smith-ctx-pi/scripts/lib/guard.mjs`, which gives every one the same frame:

- **deny** (the guard blocks): `{ block: true, reason }` with the core's reason, in
  every mode; with `ctx.hasUI` true one `ctx.ui.notify` line
  `«guard» blocked: «what»` at level `warning` also shows; no dialog opens
- **ask** (the guard asks): with `ctx.hasUI` true, `ctx.ui.confirm` titled
  `«guard»: confirm` with the core's reason as its message, waiting until the
  user answers; a yes lets the call run, a no blocks with `«guard»: the
  command was not run: the user did not approve it.`; with `ctx.hasUI` false the
  call is blocked with `«guard»: «reason» No dialog is available to ask the
  user, so the command was not run.`
- **failure** (the handler throws): block, with `«guard»: the guard failed, so
  this call was not checked and is blocked: «first line of the error»`

| File | Core | Tool | Decision |
| --- | --- | --- | --- |
| `branch-guard.mjs` | `smith-git/scripts/lib/branch-edit.mjs` | `edit`, `write` | deny an edit while the repository is on its default branch |
| `branch-name-guard.mjs` | `smith-style/scripts/lib/branch-name.mjs` | `bash` | deny a branch name that breaks the Conventional Branch pattern |
| `branch-rename-open-pr.mjs` | `smith-git/scripts/lib/branch-rename.mjs` | `bash` | deny the rename of a branch with an open pull request; ask when that cannot be verified |
| `stack-merge-guard.mjs` | `smith-gh-pr/scripts/lib/stack-merge.mjs` | `bash` | ask before `gh pr merge --delete-branch` orphans an open pull request |
| `amend-shared-commit-guard.mjs` | `smith-git/scripts/lib/amend-shared.mjs` | `bash` | ask before `git commit --amend` rewrites a commit another branch points at |
| `gh-stack-guard.mjs` | `smith-gh-pr/scripts/lib/gh-stack.mjs` | `bash` | ask before a hand-rolled stack rebase, while the `gh stack` extension is installed |

The pi guards take the working directory from `ctx.cwd`. The pi
`branch-guard` has no per-repository opt-out file and its reason names no
Claude Code tool; it judges the `edit` and `write` tools only, since no Serena
server is configured in pi. The Claude Code hook has more parts that pi does
not have: `EnterWorktree` in `branch-name-guard`, and the suggestion of
`gh-stack-guard` for a non-default `--base`.

## Content guards

Three more guards follow the frame of "Git guards" (deny, ask, failure) and are
each their own file.

**attribution-guard** (`attribution-guard.mjs`, core
`smith-style/scripts/lib/attribution-check.mjs`) blocks a `bash` commit or
pull request text, or a tool call that posts text, unless the text carries the
`Assisted-by:` line of the session. In pi the line is `Assisted-by: Pi:«model
id»`: the guard gives the model sources the model of the session
(`ctx.model`) as `PI_MODEL` and `PI_PROVIDER`, the variables that pi sets in the
shell it runs, and the source `smith-ctx-pi/scripts/attribution-model-source.sh`,
listed in `smith-style/scripts/attribution-model-sources.txt`, answers `Pi:«id»`.
The guard asks that source alone (`attribution.sh value --only «source»`), so
no Claude Code source runs whatever variables pi inherited. The recipe is the
one of `@smith-style`: write the text to a draft file, append the output of
`smith-style/scripts/attribution.sh value --only smith-ctx-pi/scripts/attribution-model-source.sh`
as `Assisted-by: «value»` (or run `attribution.sh line --only …`), then commit with
`-F`. A plain `attribution.sh` run in pi with inherited Claude Code variables
prints a Claude line; the pi guard refuses it and prints the expected Pi line.

**personal-data-guard** (`personal-data-guard.mjs`, core
`smith-guidance/scripts/lib/personal-data.mjs`) blocks any tool call whose
input spells out a protected string. In pi it protects git's `user.email` and
`user.name` (read in `ctx.cwd`), and the strings of the JSON file that the
variable `SMITH_PERSONAL_DATA_GUARD_CONFIG` names when it is set; it reads no
other file. One notice at the start of a session says so when the variable is
unset and a UI exists. A notice for a protection that is not in force (an
unreadable file) shows once while a UI exists, and the call runs. The guard
runs for every tool, so a bug in it blocks every call: recover as under
"Recovery when a guard misfires".

**skill-load-gate** (`skill-load-gate.mjs`, core
`smith-guidance/scripts/lib/skill-gate.mjs`, table
`smith-guidance/skill-gate.json`) blocks a governed action (a commit, a push, a
pull request write, a message to another person, a write of a `SKILL.md`)
while the skill that governs it is not loaded. In pi a skill counts as loaded
when, on the current branch of the session, an earlier assistant message read
its `SKILL.md` in full (no `offset`, no `limit`; the path is read as pi's read tool reads it: Unicode spaces become ASCII spaces, a leading `@` is dropped, `~/` is expanded, then a `file://` URL is converted (no trimming)) and the result is neither an error nor cut short (`details.truncation`),
or a `/skill:«name»` command was expanded into a user message. Skills that
Claude Code always loads count for nothing here: the table's `alwaysLoaded` is
not used. A command wrapped in shells too deeply to scan is put to the user in
a dialog. Rules that name Claude Code tools (a subagent spawn, a web fetch, plan
mode) match nothing in pi.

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
