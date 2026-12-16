# Intent: a harness-neutral core for erase-guard

## Problem

The decision of which shell command erases files lives inside the Claude
Code hook `smith-ctx-claude/scripts/erase-guard.mjs`, next to the code that
reads the hook's JSON input and writes its `permissionDecision` output. Pi
has no such hook, so an agent in pi can run `rm`, `git reset --hard` or
`find -delete` with nothing to stop it, although the rule
(`smith-removal/SKILL.md`, "Rule") holds for every agent.

## Proposed outcome

- One module, `smith-removal/scripts/lib/erasing-commands.mjs`, decides
  whether a command erases files and says what to do instead. It knows no
  harness: it takes a command string and returns a verdict.
- The Claude Code hook becomes a thin adapter over the module, with
  byte-for-byte the same decisions and reasons as before.
- The pi extension for the same rule (see
  `docs/smith-ctx-pi/scripts/erase-guard.mjs/`) is a second adapter over the
  same module.

## Affected users and systems

- Agents and people who run Claude Code or pi with the guard installed.
- `smith-removal/scripts/lib/erasing-commands.mjs` (new),
  `smith-ctx-claude/scripts/erase-guard.mjs` (thin adapter),
  `smith-ctx-claude/scripts/tests/erasing-calls.allowlist` (entries follow
  the moved lines), `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- The Claude Code verdicts do not change: same denials, same reasons, same
  silence, as `tests/smith-ctx-claude/scripts/erase-guard.sh` shows.
- The module names no Claude Code file, folder or variable, and no pi API.
- The module reads the shell with `smith-git/scripts/lib/shell-scan.mjs`.

## Open questions

None.

## Out of scope

- Which commands count as erasing: unchanged; the lists keep their place in
  the module as they were in the hook.
- Allowing a command after a person's yes: the guard only denies.
