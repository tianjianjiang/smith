# Spec: register the compact-time checkpoint reminder

Authoritative files: `smith-ctx-claude/scripts/on-session-compact.sh` (the hook),
`smith-mode-plan-claude/references/HOOKS.md` (the registration block and the hook
table). The scenarios are carried out by the Proof commands of `plan.md` (2026-12-16:
the test that once carried them out is gone).

## §block-registers-compact-reminder

**EARS**: The `settings.json` block in `smith-mode-plan-claude/references/HOOKS.md`
shall register `on-session-compact.sh` under the `SessionStart` matcher `compact`.

**GWT**:
- Given the JSON block under "Configure the Hooks"
- When the entries under the `compact` matcher are read
- Then one command ends in `smith-ctx-claude/scripts/on-session-compact.sh`

## §table-lists-compact-reminder

**EARS**: The hook table of `smith-mode-plan-claude/references/HOOKS.md` shall list
`on-session-compact.sh` with the event `SessionStart` (`compact`), and the install
notes shall count it among the hook scripts.

**GWT**:
- Given the hook table and the install notes
- When they are searched for `on-session-compact.sh`
- Then the table has a row for it and the install notes name it
