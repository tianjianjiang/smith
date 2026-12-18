# Intent: automatic registration of the pi extensions

## Problem

Each pi extension of smith takes effect only when someone names its file in
the user's pi settings. Twenty files are named one by one by hand, and a
new extension or a retired one needs another hand edit. A file that is retired
stays named without any message, because pi skips a missing path in silence.

## Proposed outcome

- Adding an extension to `smith-ctx-pi/scripts/` makes it load in pi once
  the primary checkout holds the merge, with no edit of the pi settings.
- Retiring an extension leaves nothing to clean up.
- The user does one step once: install the repository as a pi package, with a
  command typed in a terminal.
- Each extension stays its own file and independent of the others; no
  file lists the extensions or pulls one in for another.

## Affected users and systems

- People who run pi with the smith extensions.
- `package.json` at the repository root (new), `smith-ctx-pi/SKILL.md`,
  `smith-ctx-pi/references/EXTENSIONS.md`, and the test
  `tests/package.json.sh`.

## Constraints

- pi stays independent of Claude Code: nothing here reads a Claude Code
  folder, file, variable or transcript, and nothing runs a Claude Code hook.
  The Claude Code registration is in `docs/smith-ctx-claude/hooks.json/` and
  shares no file with this one.
- The extensions import sibling skill folders by relative path, so pi must load
  them in place from a checkout of the whole repository.
- The `package.json` holds the pi manifest and the fields npm or pi
  require, and nothing else: no dependencies, scripts or module type.
- The registration order of the repository is kept: an extension is loaded from
  the primary checkout only after the merge reaches it.

## Open questions

- None.

## Out of scope

- Registration of the Claude Code hooks (`docs/smith-ctx-claude/hooks.json/`).
- The behaviour of any extension.
- Publishing the package to npm.
