# Intent: erase-guard for pi

## Problem

Of the guards that smith runs for Claude Code as hooks, pi has only the
external-write guard (`smith-ctx-pi/scripts/external-write-guard.mjs`). In
pi, an agent can erase files with `rm`, `git reset --hard` or `find -delete`
and nothing stops it, although `smith-removal/SKILL.md` ("Rule") says every
operation is made undoable.

## Proposed outcome

- A pi extension denies a `bash` call that erases files, with the reason the
  Claude Code hook gives, which names a move into a scratch folder or
  `/usr/bin/trash`.
- The decision comes from the harness-neutral core
  `smith-removal/scripts/lib/erasing-commands.mjs`
  (`docs/smith-removal/scripts/lib/erasing-commands.mjs/`), which the Claude
  Code hook also uses.
- The extension depends on no Claude Code folder, file or variable and runs
  no Claude Code hook. The same holds for the guards that follow it in pi.
- The first guard of a series: later guards (git, attribution, personal
  data, skill loading, and the advisory kinds) follow the same pattern, each
  with its own extension file and its own documents.

## Affected users and systems

- People who run pi with the extension installed, and the agents they run.
- `smith-ctx-pi/scripts/erase-guard.mjs` (new), its test
  `tests/smith-ctx-pi/scripts/erase-guard.sh`, the test that loads every pi
  extension of the skill with pi's own loader, `smith-ctx-pi/SKILL.md` and
  `smith-ctx-pi/references/EXTENSIONS.md`.

## Constraints

- A deny does not depend on a dialog: the extension blocks in every mode,
  with or without `ctx.hasUI`.
- The extension is loaded by an absolute path in the user-level pi settings
  or by `pi -e`, as `references/EXTENSIONS.md` says for the external-write
  guard.
- Installation and registration are not part of this change; no file under
  the user's pi folder is edited.
- Pi skips an extension that fails to load and only warns; a test loads each
  extension with pi's own loader so that a failure shows before a merge.

## Open questions

- Whether every stage 1 guard blocks when its handler throws, or only some;
  until it is decided the extension blocks and names the guard and the first
  line of the error, as pi does by default for a failing `tool_call` handler.

## Out of scope

- Installing or registering the extension.
- The other pi guards; each has its own documents.
- Calls that bypass the `bash` tool: the `!` command of the user, another
  extension's `pi.exec`.
