# smith-ctx-orca — Spec (the contract)

> The why is in `intent.md`, the order of work and Proof in `plan.md`. The
> authority on flags is `orca agent launch --help` of the Orca version the
> skill names.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §launch-command

**EARS**: `smith-ctx-orca/SKILL.md` shall give the command
`orca agent launch --agent «the same agent» --worktree current --prompt «the resume instruction of the Reload block» --json`,
so that the prompt carries the resume instruction of the checkpoint's Reload
block, and every flag it names shall be printed by `orca agent launch --help`.

**GWT**:
- Given `smith-ctx-orca/SKILL.md` and the installed `orca`
- When Proof command 1 extracts each `--flag` of the skill, searches the
  help text for it, and searches the launch step for the resume instruction
- Then every flag is found and the launch step names the resume instruction

## §after-reload-block

**EARS**: The first step shall be to output the Reload block of
`@smith-checkpoint/SKILL.md`, and the launch step shall follow it.

**GWT**:
- Given `smith-ctx-orca/SKILL.md`
- When Proof command 2 prints its numbered steps
- Then the Reload block step has a lower number than the launch step

## §version

**EARS**: The skill shall name the Orca version its flags were checked
against.

**GWT**:
- Given `smith-ctx-orca/SKILL.md`
- When Proof command 3 searches for `Orca 1.4.310` and runs `orca --version`
- Then the line is found and the version printed is the same or a later
  release whose help still prints every flag of §launch-command

## §only-member-names-orca

**EARS**: No `SKILL.md` other than `smith-ctx-orca/SKILL.md` shall contain
"orca" in any letter case.

**GWT**:
- Given the branch
- When Proof command 4 searches every `SKILL.md`
- Then only `smith-ctx-orca/SKILL.md` is listed

## §catalog

**EARS**: The "Context" row of the skill table in `README.md` shall list
`smith-ctx-orca`.

**GWT**:
- Given `README.md`
- When Proof command 5 searches for the row
- Then one line holds `smith-ctx-claude`, `smith-ctx-pi`, `smith-ctx-orca`
  and `smith-serena`

## §trigger-eval

**EARS**: `evals/smith-ctx-orca/SKILL.md/skill-trigger.json` shall hold
queries that should trigger the skill and queries that should not.

**GWT**:
- Given the file
- When Proof command 6 runs `sh tools/eval/run.sh skill-trigger` on it
- Then the run reports no wrong trigger beyond the recorded baseline

## 2026-12-17 — Worker interactive-authentication channel

### §reaching-the-user-orca

**EARS**: `smith-ctx-orca/SKILL.md` shall contain a section "Reaching the
User" stating that a worker asks its coordinator with
`orca orchestration ask` and ends its turn.

**GWT**:
- Given `smith-ctx-orca/SKILL.md`
- When Proof command 12 searches for "Reaching the User" and
  "orca orchestration ask"
- Then both are present once
