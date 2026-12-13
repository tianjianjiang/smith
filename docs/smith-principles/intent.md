# Intent: smith-principles entry form

## Problem

`smith-principles/SKILL.md` is always loaded, and its twelve principles
have no common shape. Some carry a clarification of a common misreading,
some carry none, and none says how a reader checks that the principle
holds or when it does not apply. Three further defects follow:

- SOLID is defined in `smith-principles/SKILL.md` and listed again, in
  other words, in `smith-design/SKILL.md`, so it has two homes.
- Open/Closed has no check, and `smith-principles/references/SOURCES.md`
  cites no source for it, nor for Interface Segregation or Dependency
  Inversion.
- `smith-principles/references/SOURCES.md` says the acronym SINE is this
  repository's own, but a published article uses it.

## Proposed outcome

- Every principle of `smith-principles/SKILL.md` has one form: a slogan
  that carries the field's name, a Check a reader can carry out, and a
  Not line stating when the principle does not apply, where a source
  gives such a limit.
- MECE has a no-overlap check; SINE has a Check.
- The Open/Closed check says that new behavior is added through a new
  module or extension point, and that a change to an existing module
  keeps the interface its clients use.
- KISS is a procedure over candidate solutions, SINE measures a
  solution, and Occam's Razor measures an explanation.
- `smith-principles/references/SOURCES.md` cites Lehtinen 2023 for the
  acronym SINE, and Meyer 1988, Larman 2001 and Martin 1996 for
  Open/Closed, and Martin 1996 for Interface Segregation and Dependency
  Inversion.
- The SOLID list of `smith-design/SKILL.md` points to
  `smith-principles/SKILL.md`, which is the one home of SOLID.

## Affected users and systems

- Every agent session, because `smith-principles` is always loaded; the
  rules stay short.
- Authors of skills, who read the principles and their sources.
- `smith-design/SKILL.md`, which loses its own SOLID list.

## Constraints

- No parenthetical example list in a rule, and no anthropomorphic wording.
- Text that the pull request "clarify common misreadings with sources"
  added stays unless a new line replaces that very line.
- A reference from `smith-design` to `smith-principles` has no selector:
  `smith-principles` is not a `smith-axiom-*` skill, so no pointer to an
  anchor of it is allowed (`smith-axiom-identifier/SKILL.md`, "Pointer").
- Shipped as two stacked pull requests: the rule text with its sources,
  then the `smith-design` change.

## Open questions

- Confirm the adopted wording. The entry form, the Open/Closed check and
  the KISS, SINE and Occam's Razor split were adopted on a suggestion,
  and no later confirmation was recorded; answered on 2026-12-13 below:
  the three decision records are `accepted`.
- Interface Segregation and Dependency Inversion carry a Check and no Not
  line, because the sources read give no limit; confirm that this
  satisfies "every principle takes the three-part form".

## Out of scope

- The Claude Code plugin integration of `smith-design/SKILL.md`, which
  moves to another skill in its own change.
- The closing checklists ("Before You Finish") of `smith-principles` and
  `smith-design`, and the skill description, which wait for a separate
  evaluation of closing checklists.
- Tie-breaking between equally simple solutions.

## 2026-12-13: confirmed decisions, no "choose"

### Problem

The three decision records of this subject are `proposed`, and two texts of
`smith-principles/SKILL.md` use "choose": the description ("choosing an
approach") and "Before You Finish" ("choose simplest approach (KISS)").
The rule of this skill is to list candidates and pick the simplest, not to
choose.

### Proposed outcome

- The three records become `accepted`.
- The description reads "listing candidate approaches" and "Before You
  Finish" reads "list candidate approaches and pick the simplest (KISS)".
- The first open question above ("Confirm the adopted wording") is
  answered by the status change.

### Affected users and systems

- Every agent session, because the skill is always loaded.

### Constraints

- Two words of two lines change; nothing else of the skill.

### Open questions

None.

### Out of scope

- The closing checklist as a whole and the rest of the description.
