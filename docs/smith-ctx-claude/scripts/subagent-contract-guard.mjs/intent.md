# Intent: the subagent-contract verdict does not imply coverage of Workflow agents

## Problem

`smith-ctx-claude/scripts/subagent-contract-guard.mjs` checks and records
spawns through the `Agent` and `Task` tools only. Agents that the `Workflow`
tool spawns are neither checked nor recorded. `/smith-preflight` reports
`subagent-contract PASS`, or `N/A:no-spawns`, from that ledger, so a reader
takes the verdict as proof that every subagent was checked, which is false
after a `Workflow` run. The documents that describe the check do not name
the `Workflow` channel.

## Proposed outcome

- The documents of the check name the `Workflow` channel as unchecked and
  not recorded.
- The hook-firing sentence states only what the hooks documentation says:
  the rule holds for subagents in general; for agents started inside a
  `Workflow` run it is not documented there and was not observed.
- The manual checklist of the guard holds a `Workflow` step.
- The guard, its ledger and its tests stay as they are.

## Affected users and systems

- Readers of a `/smith-preflight` verdict.
- `smith-preflight/SKILL.md`, `smith-subagents/SKILL.md`,
  `smith-ctx-claude/references/HOOKS.md`.

## Constraints

- Documentation only; the choice is recorded in
  `adr/2026-12-06-workflow-docs-only.md`.
- No `settings.json` changes: nothing outside the repository.

## Open questions

- Whether to replace this with check-and-block: read the `Workflow` script
  (inline `script`, `scriptPath`, or a saved or plugin workflow `name`),
  block when the contract text is absent, and register a `Workflow` matcher
  in each profile. It needs a ruling; this change does not preclude it.

## Out of scope

- Check-and-block, and the guard, test and ledger changes it needs
  (`WORKFLOW_UNCHECKED`, `recordWorkflowRun`, rename following): not built.
  At `origin/main` none of them exists, so there is nothing to replace.
- Rebasing earlier work: none exists. The branch the earlier work named has
  no commit of its own.
- Registering a `Workflow` matcher for the guard in a profile's
  `settings.json`: outside the repository.
- Failure mode 1b, a runtime identity read, as a risk of its own across all
  channels, and failure mode 3, the read-only role gap: see
  `adr/2026-12-06-workflow-residual-risks.md`.
- A `title` and `description` list of `Workflow` input fields in
  `smith-ctx-claude/references/HOOKS.md`: that file holds no such list, so
  there is nothing to complete. "Agent|Task" in its guard rows stays, because
  it is the guard's matcher and remains correct.
- Suites report: re-run in this change's Proof instead of relying on an
  earlier unsaved result.
