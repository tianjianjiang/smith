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
`smith-ctx-claude/evals/skill-trigger/smith-checkpoint.json` shall not say
that the stop hook handed over a label, and the one about the stop hook
shall still name the stop hook.

**GWT**:
- Given the eval file
- When Proofs 4 and 5 search its `should_trigger` queries
- Then none holds `handed me a label`, and one holds `stop hook`
