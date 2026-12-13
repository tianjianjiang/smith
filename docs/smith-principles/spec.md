# smith-principles entry form — Spec (the contract)

> The why is in `intent.md`; the order of work is in `plan.md`; the
> decisions are in `adr/`. The rules are the "Critical Rules" of
> `smith-principles/SKILL.md`; the sources are
> `smith-principles/references/SOURCES.md`. Each scenario is carried out
> by the matching command under "Proof" in `plan.md`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §entry-form

**EARS**: Every principle of "Critical Rules" in `smith-principles/SKILL.md`
shall be one top-level bullet, the slogan, followed by a sub-bullet that
begins `Check:`; where a source states a limit, a further sub-bullet
begins `Not`.

**GWT**:
- Given `smith-principles/SKILL.md`
- When the top-level bullets of "Critical Rules" and the sub-bullets that
  begin `Check:` are counted
- Then both counts are 12, and each principle named in `intent.md`
  (DRY, KISS, YAGNI, Single Responsibility, Open/Closed, Liskov
  Substitution, Interface Segregation, Dependency Inversion, MECE,
  Occam's Razor, via negativa, SINE) has its Check

## §mece-no-overlap

**EARS**: The MECE Check shall require that no item is in two groups.

**GWT**:
- Given the MECE bullet
- When its Check is read
- Then it holds the words "no item in two groups" and names the boundary
  or an "other" group

## §sine-check

**EARS**: The SINE bullet shall carry a Check that each part can be
changed without changing the parts around it.

**GWT**:
- Given the SINE bullet
- When its Check is read
- Then it holds "each part can be changed without changing the parts
  around it"

## §open-closed-check

**EARS**: The Open/Closed Check shall state that new behavior is added
through a new module or extension point and that a change to an existing
module keeps the interface its clients use, and shall hold no clause
about fixing a defect.

**GWT**:
- Given the Open/Closed bullet
- When its Check is read
- Then it holds "new behavior is added through a new module or extension
  point; a change to an existing module keeps the interface its clients
  use" and holds neither "defect" nor "bug"

## §measure-split

**EARS**: The KISS Check shall apply to candidate solutions, the SINE
bullet shall define simple as not interleaved and having few moving
parts, and the Occam's Razor Check shall apply to explanations.

**GWT**:
- Given the three bullets
- When their Checks are read
- Then KISS names "solutions", SINE names "interleaved" and "moving
  parts", and Occam's Razor names "explanations"

## §wording

**EARS**: The Critical Rules shall hold no parenthetical list of examples
and none of the anthropomorphic words "choose", "chosen", "seems",
"familiar to you".

**GWT**:
- Given the "Critical Rules" section of `smith-principles/SKILL.md`
- When it is searched for those words and for a parenthesis that holds a
  comma-separated list of examples
- Then the search finds none

## §sources

**EARS**: `smith-principles/references/SOURCES.md` shall cite Lehtinen
2023 for the acronym SINE and shall not call the acronym this
repository's own; it shall cite Meyer 1988 p.23, Larman 2001 and Martin
1996 for Open/Closed, and Martin 1996 for Interface Segregation and
Dependency Inversion.

**GWT**:
- Given `smith-principles/references/SOURCES.md`
- When it is searched for "Lehtinen", "Meyer", "Larman" and the three
  Martin 1996 titles, and for "repository's own"
- Then each name and title is found and "repository's own" is not

## §solid-one-home

**EARS**: `smith-design/SKILL.md` shall refer to `smith-principles/SKILL.md`
for the SOLID principles, without a selector, and shall not list the
five principles again.

**GWT**:
- Given `smith-design/SKILL.md`
- When "Before You Finish" is read
- Then it holds a reference to `@smith-principles/SKILL.md` and none of
  the five lines that restate a SOLID principle

## §anchors-hold

**EARS**: While the change is in place, the anchor check of
`smith-axiom-identifier` shall report no problem for the repository.

**GWT**:
- Given the repository at the change
- When `sh smith-axiom-identifier/scripts/verify-anchors.sh` runs
- Then it exits 0

## 2026-12-13: §no-choose

**EARS**: `smith-principles/SKILL.md` shall hold neither "choose" nor
"choosing", and its description and "Before You Finish" shall say that
candidate approaches are listed and the simplest is picked.

**GWT**:
- Given `smith-principles/SKILL.md`
- When Proof commands 1 and 2 search it
- Then it finds no "choos" and finds "listing candidate approaches" and
  "list candidate approaches and pick the simplest" once each
