# Spec: correct the stale auto-mode claim in smith-ctx-claude/REFERENCE.md

## Requirements

### RF-1

The `auto` entry of "Permission Modes" in `smith-ctx-claude/REFERENCE.md`
shall not state a minimum version of v2.1.83 or a plan restriction, and shall
state the requirements of https://code.claude.com/docs/en/permission-modes.md:
the built-in starting mode version, a supported model, and the administrator
switch-off.

- Given the `auto` entry of "Permission Modes"
- When it is read
- Then it contains neither `v2.1.83` nor `Max/Team/Enterprise/API`, and it
  names `v2.1.283`, the supported-model requirement and
  `permissions.disableAutoMode`.

### RF-2

Where `defaultMode: "auto"` is set, the `auto` entry shall say it takes
effect only in `~/.claude/settings.json` and not in either project settings
file.

- Given the `auto` entry
- When it is read
- Then it names `.claude/settings.json` and `.claude/settings.local.json` as
  files that ignore the value.
