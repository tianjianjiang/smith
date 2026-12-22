---
name: smith-axiom-objective
description: Objective specification and stopping rule for smith skills, which say when a process is done and when a loop stops. Always active. Use when stating or checking the criteria that end a piece of work, or when writing or following a rule that ends a loop.
---

# Objective Specification

**Scope:** The objective specification of a process and the stopping rule of a loop
**Prerequisites:** None

<a name="objective-specification-v0.2.0-sha256-e4b3cd687912862424578d7c4c08d5fee67187a1f1bbfd223eab139554cf9aca"></a>
## Objective Specification

- An objective specification is "a directive information entity that
  describes an intended process endpoint": Information Artifact Ontology
  `IAO_0000005` (http://purl.obolibrary.org/obo/IAO_0000005)
- State its criteria before the process is judged against them
- A process is done only when the criteria its objective specification
  states are met at its end: `OBI_0000417` achieves_planned_objective
  (http://purl.obolibrary.org/obo/OBI_0000417), "obtains between a planned
  process and a objective specification when the criteria specified in the
  objective specification are met at the end of the planned process"
- An empty result, or a result that contradicts a stated pass condition,
  a control check or an earlier measurement of the same quantity, does
  not show a criterion met; flag it
- One objective specification is shared by every work item of a kind and
  checked every time
- A work item's own objective specification adds criteria to the shared
  one and never replaces or weakens it
- Only the user may change a work item's own criteria; the shared one is
  never weakened

<a name="stopping-rule-v0.3.0-sha256-27f71975fd665a3e76227160550cc5e26fa693ce8832a93f1c78e220d9071fe7"></a>
## Stopping Rule

- A stopping rule, after Ontology for Biomedical Investigations
  `OBI_0500022` (http://purl.obolibrary.org/obo/OBI_0500022), "is_a rule
  which causes a stopping process to happen"
- At the end of each round it checks whether the objective specification
  is met; once it is met, the loop is converged
- A loop that ends without the objective specification met, whatever the
  reason, is in a terminal non-converged state: escalate to the user and
  never report it as converged
- A round limit is a parameter of the loop that uses the rule; unless the
  loop states another, it is three
- A fix that waits on a later event stays open: record the check and what triggers it

## Related

- `docs/smith-axiom-objective/` - Intent and decision records

## Before You Finish

- After editing an anchored section, update hash, version and pointers,
  then run the check
