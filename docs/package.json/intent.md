# Intent: automatic registration of the pi extensions

## Problem

Each pi extension of smith takes effect only when someone names its file in
the user's pi settings. Twenty files are named one by one by hand, and a
new extension or a retired one needs another hand edit. A file that is retired
stays named without any message, because pi skips a missing path in silence.

## Proposed outcome

- Adding an extension to `smith-ctx-pi/scripts/` makes it load in pi once
  the installed copy holds the merge, with no edit of the pi settings.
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
  the installed copy only after the merge reaches it.

## Open questions

- None.

## Out of scope

- Registration of the Claude Code hooks (`docs/smith-ctx-claude/hooks.json/`).
- The behaviour of any extension.
- Publishing the package to npm.

## 2026-12-23: the skills ship in the same package

### Problem

The extensions install as a pi package, but the skills do not. A person who
runs pi with smith does a second step: a `skills` entry in the user's pi
settings that names the checkout. The two steps can drift apart (the extensions
from one checkout, the skills from another), and the second step is a hand edit
that nothing checks. Linking the skill folders into pi's own skills folder was
tried and is not wanted: a link of a skill root leaked the skills of other
repositories and dirtied the checkout, and pi's documentation says a linked
resource root must be listed directly.

### Proposed outcome

- One install, `pi install «local path»` or
  `pi install git:github.com/tianjianjiang/smith`, gives pi the extensions and
  the skills together, each skill once.
- A new skill folder `smith-«name»/` at the repository root is offered by pi
  once the checkout holds it, with no edit of a list.
- The retired skills in `.deprecated/` stay out, and so does any skill folder
  or link of another repository that the checkout may hold.
- The `skills` entry in the user's pi settings is dropped after the package
  carries the skills; the person who owns the settings changes it, not this
  change.

### Affected users and systems

- People who run pi with smith.
- `package.json` at the repository root, the pi lines of the Quick start in
  `README.md`, and the test `tests/package.json.sh`.
- The extension `smith-ctx-pi/scripts/skill-load-gate.mjs`, which is read for
  what changes and is not edited.

### Constraints

- This change is the pi half only. Packaging smith as a Claude Code plugin is
  another change and shares no file with this one.
- The manifest holds the pi resource lists and the fields npm or pi require,
  and nothing else.
- `AGENTS.md` is not a pi package resource, so an extension delivers the
  always-loaded instructions
  ([2026-12-24-instructions-from-install](../.claude-plugin/adr/2026-12-24-instructions-from-install.md)).

### Open questions

- None.

### Out of scope

- The Claude Code plugin form of smith.
- Changing the user's pi settings or the link of `AGENTS.md`.
- Publishing to npm, and a live check of the git source before this change is
  merged (the git source clones the default branch, which lacks the manifest
  until then).
- The behaviour of any skill or extension.
