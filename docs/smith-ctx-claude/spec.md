# Stop hook text — Spec (the contract)

> The why is in `intent.md`, the order of work in `plan.md`. The authority on
> hook behaviour is `smith-ctx-claude/scripts/enforce-clear.sh` and the
> state table in `smith-ctx-claude/references/auto-context-reset/spec.md`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §no-invented-directive

**EARS**: The "When stop hook triggers" list of
`smith-ctx-claude/SKILL.md` shall not say that the hook hands over a
label, plan path or body path, and shall not use the phrase "invoke
directive".

**GWT**:
- Given `smith-ctx-claude/SKILL.md`
- When Proof 1 searches it for `invoke directive`
- Then there is no match

## §points-to-authorities

**EARS**: Where the list tells the agent how to get the label and plan
path, it shall name `@smith-checkpoint`, and the skill shall keep naming the
state table `smith-ctx-claude/references/auto-context-reset/spec.md`
"Stop hook states".

**GWT**:
- Given `smith-ctx-claude/SKILL.md`
- When Proofs 2 and 3 read the list item that invokes `/smith-checkpoint`
  and search the file for the state table pointer
- Then the item names `@smith-checkpoint`, and the file names the state
  table path and "Stop hook states"

## §eval-query-truthful

**EARS**: The queries of
`evals/smith-checkpoint/SKILL.md/skill-trigger.json` shall not say
that the stop hook handed over a label, and the one about the stop hook
shall still name the stop hook.

**GWT**:
- Given the eval file
- When Proofs 4 and 5 search its `should_trigger` queries
- Then none holds `handed me a label`, and one holds `stop hook`

## 2026-12-15: Claude Code-only content from AGENTS.md

Ids below belong to this section; "Proof command" is the numbered command of
the section of `docs/AGENTS.md/plan.md` dated 2026-12-15.

### §reference-skill-tool

**EARS**: The section "Skills Directory Integration" of `REFERENCE.md` shall
tell the reader to invoke a skill via the Skill tool and to read a `SKILL.md`
by hand only to quote or edit it.

**GWT**:
- Given `smith-ctx-claude/REFERENCE.md`
- When Proof command 2 searches for "invoke the skill via the Skill tool"
- Then it prints one line of `REFERENCE.md`

### §reference-pointers

**EARS**: The same section shall point to `smith-skills`, `smith-git`,
`smith-worktree` and `smith-checkpoint` without restating their rules.

**GWT**:
- Given `smith-ctx-claude/REFERENCE.md`
- When Proof command 4 searches that section
- Then it finds the four pointers and no "auto-loads"

### §skill-unchanged

**EARS**: `smith-ctx-claude/SKILL.md` and the scripts of `smith-ctx-claude`
shall not change.

**GWT**:
- Given the branch and `origin/main`
- When Proof command 8 diffs `smith-ctx-claude` except `REFERENCE.md`
- Then it prints nothing

## 2026-12-15: who executes a reset in Claude Code

The requirement is §claude-reset-actor of `docs/smith-ctx/spec.md`, section
dated 2026-12-15; its scenario is carried out by Proof command 4 of
`docs/smith-ctx/plan.md`, section of the same date.

## 2026-12-17 — Interactive-authentication constraint

### §reaching-the-user-claude

**EARS**: `smith-ctx-claude/REFERENCE.md` "Agent Dispatch Protocol" shall
contain a "Reaching the User" paragraph stating that a Claude Code subagent
has no `AskUserQuestion` and that work needing the user stays in the main
conversation or goes to a delegate with a user-facing channel.

**GWT**:
- Given `smith-ctx-claude/REFERENCE.md`
- When Proof command 11 searches for "Reaching the User" and "AskUserQuestion"
- Then both are present once in "Agent Dispatch Protocol"
