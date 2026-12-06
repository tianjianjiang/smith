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

## 2026-12-07: verified subagent delivery facts (pull request 330)

### RF-3

The "Subagents" entry of "Agent Features" in `smith-ctx-claude/REFERENCE.md`
shall not state a fixed context size or `run_in_background` as the way to
background a subagent, and shall state that a subagent started from the main
conversation runs in the background by default and that its result arrives as
a completion notification.

- Given the "Subagents" entry
- When it is read
- Then it contains neither `200k` nor `run_in_background`, and it contains
  `completion notification`.

### RF-4

Every version, setting name and behaviour in the entry shall come from
https://code.claude.com/docs/en/sub-agents,
https://code.claude.com/docs/en/tools-reference or
https://code.claude.com/docs/en/changelog, and the entry shall give the date
they were read.

- Given the "Subagents" entry
- When it is read
- Then it names the three addresses and `2026-12-07`.

### RF-5

Where the entry tells how to make Claude wait for a subagent, it shall say
that the setting applies to a new session, and shall mark what the pages do
not state.

- Given the "Subagents" entry
- When it is read
- Then it contains `CLAUDE_CODE_FORK_SUBAGENT=0` with the instruction to run
  `claude` again, and `Not stated in the pages read on 2026-12-07`.

### RF-6

The event list of `smith-ctx-claude/SKILL.md` and the taxonomy of
`smith-ctx-claude/REFERENCE.md` shall each list the background-subagent
completion event.

- Given both lists
- When they are read
- Then each names the event: `background-subagent` followed by `completion`
  on the next line in the event list, and `Background subagent completion` in
  the taxonomy.

### RF-7

`smith-ralph/references/ORCHESTRATION.md` shall name the subagent tool
`Agent`, shall not state a fixed context size, and shall have the parent wait
for the worker's completion notification before it reads the result.

- Given the page
- When it is read
- Then it contains neither `Task tool`, `Task(subagent_type` nor `200k`, and
  step 5 names the completion notification.
