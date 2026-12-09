# smith-design SOLID reference — Spec (the contract)

> The why is in `intent.md`; the order of work is in `plan.md`. The rule
> is the "Before You Finish" section of `smith-design/SKILL.md`; each
> scenario is carried out by the matching command under "Proof" in
> `plan.md`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §solid-reference

**EARS**: When designing or reviewing architecture, `smith-design/SKILL.md`
shall refer to `smith-principles/SKILL.md` for the SOLID principles,
without a selector.

**GWT**:
- Given `smith-design/SKILL.md`
- When its "Before You Finish" section is read
- Then it holds `@smith-principles/SKILL.md` and no `#` selector after it

## §no-second-list

**EARS**: `smith-design/SKILL.md` shall not state the five SOLID principles
again.

**GWT**:
- Given `smith-design/SKILL.md`
- When it is searched for the five lines that restated the principles
  ("Apply Single Responsibility", "Design for extension without
  modification", "Ensure subtypes are substitutable", "Prefer small,
  focused interfaces", "Depend on abstractions, not implementations")
- Then none is found

## §anchors-hold

**EARS**: While the change is in place, the anchor check of
`smith-axiom-identifier` shall report no problem for the repository.

**GWT**:
- Given the repository at the change
- When `sh smith-axiom-identifier/scripts/verify-anchors.sh` runs
- Then it exits 0

## 2026-12-10: the subagent tool is named Agent

### §subagent-tool-name

**EARS**: `smith-design/SKILL.md` shall name the tool that spawns a subagent `Agent` and shall not name it `Task`.

**GWT**:
- Given `smith-design/SKILL.md`
- When it is searched for the phrase "Task tool"
- Then none is found, and the line that named the tool now says "Agent tool"
