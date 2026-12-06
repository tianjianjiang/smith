# subagent-contract-guard and the Workflow tool — Spec (the contract)

> The why is in `intent.md`, the decisions in `adr/`, the order of work in
> `plan.md`. Documents under test: `smith-preflight/SKILL.md`,
> `smith-subagents/SKILL.md` and `smith-ctx-claude/references/HOOKS.md`;
> the guard is `smith-ctx-claude/scripts/subagent-contract-guard.mjs`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then. Each
scenario is carried out by the `rg` command named for it in `plan.md` Proof.

## §preflight-names-workflow

**EARS**: The `subagent-contract` section of `smith-preflight/SKILL.md`
shall state that agents spawned by the `Workflow` tool are not recorded in
the ledger, so a `PASS` or `N/A:no-spawns` verdict says nothing about them.

**GWT**:
- Given `smith-preflight/SKILL.md`
- When `Workflow` is searched in the subagent-contract section
- Then the limits paragraph names it next to the `Agent`/`Task` channel

## §hooks-names-workflow

**EARS**: The verdict paragraph of the guard's section in `HOOKS.md` shall
name the `Workflow` tool among the channels the ledger never sees.

**GWT**:
- Given `smith-ctx-claude/references/HOOKS.md`
- When the paragraph after "Read that verdict" is read
- Then it names `Workflow` beside the skill and cloud-review channels

## §hooks-firing-not-asserted

**EARS**: Where `HOOKS.md` discusses the personal-data guard's reach, it
shall state that the hooks documentation covers subagents in general, and
that firing for agents started inside a `Workflow` run is not documented
there and was not observed; it shall not assert that it fires.

**GWT**:
- Given `HOOKS.md`
- When the "Not covered" paragraph of the personal-data guard is read
- Then it cites the hooks documentation for subagents in general and says
  firing inside `Workflow` is not documented and not observed

## §subagents-names-workflow

**EARS**: The enforcement paragraph of `smith-subagents/SKILL.md` shall
state that a `Workflow` agent prompt is not checked and that the contract is
to be pasted into it.

**GWT**:
- Given `smith-subagents/SKILL.md`
- When the paragraph after "Enforced deterministically" is read
- Then it names `Workflow` as unchecked and tells the reader to paste the
  contract

## §checklist-workflow-step

**EARS**: The manual checklist entry for the guard in `HOOKS.md` shall hold
a step that runs a `Workflow` call and confirms the guard neither blocks nor
records it.

**GWT**:
- Given `HOOKS.md` checklist entry 20
- When the entry is read
- Then a `Workflow` step is present

## §guard-unchanged

**EARS**: The guard shall keep `SPAWN_TOOLS` equal to `Agent` and `Task`.

**GWT**:
- Given `subagent-contract-guard.mjs`
- When `SPAWN_TOOLS` is read
- Then it lists `Agent` and `Task` only, and the suite
  `smith-ctx-claude/scripts/tests/subagent-contract-guard.test.sh` passes
