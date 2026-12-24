# Spec: automatic registration of the Claude Code hooks

> The why is in `intent.md`; the decisions are in `adr/`. The registration is
> `smith-ctx-claude/hooks.json`, named by `.claude-plugin/plugin.json` and
> offered by `.claude-plugin/marketplace.json`. The tests are in
> `tests/smith-ctx-claude/hooks.json.sh`. The form of a plugin, its hooks file
> and its marketplace is Claude Code's
> (https://code.claude.com/docs/en/plugins-reference and
> https://code.claude.com/docs/en/plugin-marketplaces, retrieved 2026-12-18);
> `claude plugin validate` checks it.

## §one-file

**EARS**: The file `smith-ctx-claude/hooks.json` shall hold every Claude Code
hook handler of this repository, and no other file shall register one.

**GWT**:
- Given the hooks table of `README.md`
- When each script path in its Script column is looked up in `hooks.json`
- Then every path occurs in a command of `hooks.json`.

## §plugin-root

**EARS**: Each command of `hooks.json` shall name its script through
`${CLAUDE_PLUGIN_ROOT}` inside double quotes, and shall name no home folder,
absolute path or profile folder.

**GWT**:
- Given every `command` of `hooks.json`
- When it is scanned for a script path
- Then each path starts with `"${CLAUDE_PLUGIN_ROOT}/`, and `$HOME`, `~` and a
  leading `/` do not occur.

## §scripts-exist

**EARS**: When a command of `hooks.json` names a script, the script shall exist
in the repository, and shall be executable when the command runs it directly.

**GWT**:
- Given `hooks.json` as committed
- When each script path is resolved against the repository root
- Then each exists, and each command that is the path itself is executable.

## §retired-entry

**EARS**: If an entry of `hooks.json` names a script that the repository does
not have, then the test shall fail and name the entry.

**GWT**:
- Given a copy of `hooks.json` with one entry for a script that does not exist
- When the same check runs on the copy
- Then it fails and its output names that script.

## §no-repeat

**EARS**: The file shall not register the same command twice for the same
event and matcher.

**GWT**:
- Given the handlers of `hooks.json` grouped by event, matcher and command
- When a group holds more than one handler
- Then the test fails; as committed, no group does.

## §manifest

> Replaced by `§plugin-manifest` of `docs/.claude-plugin/spec.md`: the plugin is
> named `smith` and the marketplace carries the map `renames`.

**EARS**: `.claude-plugin/plugin.json` shall name `smith-ctx-claude/hooks.json`
as its hooks file and shall carry no `version`; `.claude-plugin/marketplace.json`
shall list the plugin `smith-hooks` with the source `./`.

**GWT**:
- Given the two manifests
- When their fields are read
- Then `plugin.json` has `hooks` equal to `./smith-ctx-claude/hooks.json` and no
  `version`, and `marketplace.json` has a plugin named `smith-hooks` whose
  `source` is `./`.

## §valid

**EARS**: Where `claude` is on `PATH`, `claude plugin validate` of the
repository root shall succeed and list each handler of `hooks.json` once.

**GWT**:
- Given `claude` on `PATH`
- When `claude plugin validate «root»` runs
- Then it exits 0 and its `hooks:` lines number as many as the handlers of
  `hooks.json`; without `claude` the check is skipped and says so.

## §timeout-seconds

**EARS**: Where a handler of `smith-ctx-claude/hooks.json` has a `timeout`, it
shall be a number of seconds from 1 to 600, the unit Claude Code counts it in
and the time it gives a command handler when none is set
(https://code.claude.com/docs/en/hooks, "Common fields" and "Timeouts"). The
figures are in
[2026-12-20-timeouts-in-seconds](adr/2026-12-20-timeouts-in-seconds.md).

**GWT**:
- Given `smith-ctx-claude/hooks.json`
- When every `timeout` is read
- Then each is a number from 1 to 600, and the test fails naming a handler
  whose `timeout` is `5000`.
- Given the `compact` group of `SessionStart`
- When its handlers are read
- Then each has a `timeout`, as the other handlers of its block have
  (`docs/smith-ctx-claude/scripts/on-session-compact.sh/intent.md`).

## §memories-link

**EARS**: The file shall register `smith-serena/scripts/link-worktree-memories.sh`
for the `SessionStart` event.

**GWT**:
- Given `hooks.json`
- When its `SessionStart` handlers are listed
- Then one runs `link-worktree-memories.sh`.

## §cleanup

**EARS**: When the cleanup filter of `smith-ctx-claude/references/HOOKS.md`
"Registration" runs on a settings file, it shall remove every handler whose
command names a smith script, remove an event or matcher group that is left
empty, and keep every other handler and every other key unchanged.

**GWT**:
- Given the fixture `tools/test/fixtures/smith-ctx-claude/hooks.json/settings.json`
  with smith handlers, a handler of another tool in the same group, a group of
  smith handlers only, and a key outside `hooks`
- When the filter runs on it
- Then the other tool's handler and the key remain, no command names a smith
  script, and no empty group remains.

## §independent

**EARS**: The pi extensions and `package.json` shall name no file added by this
change.

**GWT**:
- Given `package.json` and `smith-ctx-pi/scripts/*.mjs`
- When searched for `hooks.json`, `.claude-plugin` and `CLAUDE_PLUGIN_ROOT`
- Then nothing is found.
