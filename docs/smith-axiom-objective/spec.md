# smith-axiom-objective: Spec

> The why is in `intent.md`; the order of work is in `plan.md`; the decisions
> are in `adr/`. The authoritative text is `smith-axiom-objective/SKILL.md`.
> The anchor check is `smith-axiom-identifier/scripts/verify-anchors.sh`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then. A
scenario is carried out by the command under "Proof" of `plan.md`.

## OB-1 The member is always loaded

**EARS**: The "Always loaded" line of `AGENTS.md` shall list
`@smith-axiom-objective/SKILL.md`.

**GWT**:
- Given `smith-axiom-objective/SKILL.md` holds anchors
- When `sh smith-axiom-identifier/scripts/verify-anchors.sh` runs
- Then it reports 0 problems, and with the entry removed from the line it reports that the skill "is not on the "Always loaded" line"

## OB-2 Two anchored sections

**EARS**: `smith-axiom-objective/SKILL.md` shall hold the sections "Objective
Specification" and "Stopping Rule", each under an anchor of the form
`«label»-v«version»-sha256-«hash»` whose hash matches the section: version
0.1.0 for "Objective Specification" and, since OB-12, 0.2.0 for "Stopping
Rule".

**GWT**:
- Given the file
- When `verify-anchors.sh` runs
- Then it reports 0 problems, and after any edit of a section without the hash updated it reports that the anchor does not match its section

## OB-3 The objective specification

**EARS**: The "Objective Specification" section shall define an objective
specification by `IAO_0000005`, say that its criteria are stated before the
process is judged, that a process is done only when those criteria are met at
its end (`OBI_0000417`), that one objective specification is shared by every
work item of a kind and checked every time, and that a work item's own
objective specification adds criteria and never replaces or weakens the shared
one.

**GWT**:
- Given the section
- When a reader looks for when a process is done
- Then the five statements are there, with the two ontology identifiers

## OB-4 The stopping rule

**EARS**: The "Stopping Rule" section shall define a stopping rule by
`OBI_0500022`, say that it checks at the end of each round whether the
objective specification is met and that the loop is then converged, that a loop
ending without it met, a reached round limit included, is in a terminal
non-converged state which is escalated to the user and never reported as
converged, and that a round limit is a parameter of the loop that uses the rule
(see OB-12); the section shall not say that the rule is a part of the objective
specification.

**GWT**:
- Given the section
- When a reader looks for when a loop stops and what a loop that cannot stop does
- Then the statements are there, and `git grep -n "part of" -- smith-axiom-objective/SKILL.md` prints nothing

## OB-5 The member uses general wording only

**EARS**: `smith-axiom-objective/SKILL.md` shall hold none of the words
"definition of done", "acceptance criteria", "Scrum", "a change", "the change", "commit type",
"stated goal" and "finding".

**GWT**:
- Given the file
- When `git grep -n -i -e "definition of done" -e "acceptance criteri" -e scrum -e "a change" -e "the change" -e "commit type" -e "stated goal" -e finding -- smith-axiom-objective/SKILL.md` runs
- Then it prints nothing

## OB-6 smith-review points to the anchors

**EARS**: Step 0 and step 5 of `smith-review/SKILL.md` shall each carry a
pointer, with the full anchor id, to the matching section; step 0 shall state
the change's own criteria (the checkable conditions that its commit type and
stated goal require) as an addition to the shared definition of done, and the
Required label shall name the shared definition of done or those criteria; step 5 shall keep Critical or Required as the review's
test of the stopping rule; and the file shall carry the pointer notice once
above its first pointer.

**GWT**:
- Given `smith-review/SKILL.md`
- When `verify-anchors.sh` runs
- Then it reports 0 problems, `git grep -c "@smith-axiom-objective/SKILL.md#" -- smith-review/SKILL.md` prints 2, and neither step says "part of"

## OB-7 smith-review keeps its review-specific parts

**EARS**: `smith-review/SKILL.md` shall keep the severity labels Critical,
Required, Optional, Nit and FYI, the reviewer-blind rounds, the receipt, and
the rule that the main thread marks a finding closed.

**GWT**:
- Given the file after the change
- When `git diff origin/main -- smith-review/SKILL.md` is read
- Then those four parts keep their behaviour and no sentence about the receipt or about who closes a finding is removed or reworded (the Required label now names the shared definition of done or the change's own criteria)

## OB-8 The mapping in smith-sdlc

**EARS**: `smith-sdlc/SKILL.md` shall carry a pointer to the "Objective
Specification" anchor and say that the shared objective specification is the
`plan.md` section "Definition of done", which names its sources and does not
restate them, that a work item's own criteria are the success criteria of
`intent.md` and the EARS requirements with their Given-When-Then acceptance
scenarios in `spec.md`, that `plan.md` "Proof" shows them met, and that an ADR
records a decision and not a criterion; and it shall list "Definition of done"
among the `plan.md` headings.

**GWT**:
- Given `smith-sdlc/SKILL.md` and `smith-sdlc/references/PLAYBOOK.md`
- When `verify-anchors.sh` runs and `git grep -n "Definition of done" -- smith-sdlc` is read
- Then it reports 0 problems, and the grep prints the template sentence and the PLAYBOOK note

## OB-9 Registration

**EARS**: `README.md` and `smith-ctx-claude/REFERENCE.md` shall list
`smith-axiom-objective` where they list `smith-axiom-identifier`, and
`README.md` shall name no new number of skills.

**GWT**:
- Given the two files
- When `git grep -n "smith-axiom-objective" -- README.md smith-ctx-claude/REFERENCE.md` runs
- Then it prints the Core row of `README.md` and the two entries of `REFERENCE.md` (the skill list and the description list), and `README.md` holds no new count

## OB-10 Budget

**EARS**: `smith-axiom-objective/SKILL.md` shall stay under 2000 tokens
(`AGENTS.md`, per-skill budget).

**GWT**:
- Given the file
- When its `cl100k_base` tokens are counted
- Then the count is below 2000

## OB-11 Only the user changes a work item's own criteria

**EARS**: The "Objective Specification" section shall say that only the user may change a work item's own criteria and that the shared objective specification is never weakened; the Required label of `smith-review/SKILL.md` shall allow a deferral for the change's own criteria only.

**GWT**:
- Given a Required finding that the change misses its own criteria, and the user agrees to defer it
- When the review applies the Required label and the stopping rule
- Then the deferral counts as the user changing those criteria and the loop may converge; for a finding that the change misses the shared definition of done, no deferral applies

## OB-12 Default round limit

**EARS**: The last bullet of the "Stopping Rule" section shall say that a
round limit is a parameter of the loop that uses the rule and that, unless
the loop states another, it is three; the anchor of the section shall be
`stopping-rule-v0.2.0-sha256-«hash»` and no pointer shall name the earlier
id.

**GWT**:
- Given the section and the files that point to it
- When `git grep -n "stopping-rule-v0.1.0" -- "smith-*/SKILL.md"` runs and
  `smith-axiom-identifier/scripts/verify-anchors.sh` runs
- Then the first prints nothing and the second exits 0, and
  `git grep -n "it is three" -- smith-axiom-objective/SKILL.md` prints one
  line

## OB-13 The done-and-flag bullet

**EARS**: The "Objective Specification" section shall carry, directly after
the bullet on when a process is done, the bullet "An empty result, or a
result that contradicts a stated pass condition, a control check or an
earlier measurement of the same quantity, does not show a criterion met;
flag it"; the anchor of the section shall be
`objective-specification-v0.2.0-sha256-«hash»` and no pointer shall name the
earlier id. Since this requirement OB-2 reads version 0.2.0 for both
sections, and OB-5 still holds for the new bullet.

**GWT**:
- Given the section and the files that point to it
- When `git grep -n "objective-specification-v0.1.0" -- "smith-*/SKILL.md"`
  runs and `smith-axiom-identifier/scripts/verify-anchors.sh` runs
- Then the first prints nothing and the second exits 0, and
  `git grep -n -F "does not show a criterion met; flag it" -- smith-axiom-objective/SKILL.md`
  prints one line

## OB-14 A fix that waits on a later event stays open

**EARS**: The "Stopping Rule" section shall end with the bullet "A fix that
waits on a later event stays open: record the check and what triggers it"; the anchor of the section
shall be `stopping-rule-v0.3.0-sha256-«hash»` and no pointer shall name the
earlier id. OB-5 still holds for the new bullet, and the bullet names no
store, tool or product.

**GWT**:
- Given the section and the files that point to it
- When `git grep -n "stopping-rule-v0.2.0" -- "smith-*/SKILL.md"` runs and
  `smith-axiom-identifier/scripts/verify-anchors.sh` runs
- Then the first prints nothing and the second exits 0, and
  `git grep -n -F "waits on a later event stays open" -- smith-axiom-objective/SKILL.md`
  prints one line

## OB-15 smith-checkpoint points to the rule

Pointers in this file need the smith-axiom skills; if one is not loaded, stop and ask the user.

**EARS**: Where `smith-checkpoint/SKILL.md` gives the format of next steps,
the line shall read "Next steps: action verb + brief context; for a fix that
waits on an event, see
`@smith-axiom-objective/SKILL.md#stopping-rule-v0.3.0-sha256-27f71975fd665a3e76227160550cc5e26fa693ce8832a93f1c78e220d9071fe7`", and
`smith-checkpoint/SKILL.md` shall not restate the rule.

**GWT**:
- Given the next-steps format rule of `smith-checkpoint/SKILL.md`
- When `git grep -n -F "for a fix that waits on an event" -- smith-checkpoint/SKILL.md` runs and
  `smith-axiom-identifier/scripts/verify-anchors.sh` runs
- Then the first prints one line that carries the pointer and not the words
  "stays open", and the second exits 0
