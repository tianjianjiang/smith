# Intent: smith skills are atomic and named from general to specific

## Problem

A smith skill that covers several concerns loads for readers who want only
one of them, and a reader who wants a second concern cannot take it
without the first. Skill names grow without a pattern, so a family of
related skills is hard to see in a listing. `smith-skills/SKILL.md`, the
guide for authoring skills, says neither how large a skill is nor how it
is named.

## Proposed outcome

- `smith-skills/SKILL.md` states, under "Critical Rules", that each smith
  skill is atomic: one concern that one role asks to change, one trigger in
  its `description`, and usable when invoked alone.
- The same section states that skill names run from general to specific,
  `smith-«family»-«member»[-«variant»]`, in flat folders because a skill's
  `name` must match its directory, and that a family has a root skill only
  when it holds knowledge its members share.
- The rule applies to skills created or edited from now on; existing
  skills change only when a change touches them.
- A test fails when the rule's text is altered or removed, or when a skill's `name`
  differs from its folder.

## Affected users and systems

- Authors of smith skills, who follow `smith-skills/SKILL.md`.
- Agents that load a skill by its `description` and name.
- The test suite under `smith-skills/scripts/tests/`.

## Constraints

- Skill folders stay flat under the repository root.
- Skills are not renamed or split in this change.
- The rule uses general wording, without parenthetical examples.

## Open questions

- Which existing skills are split or renamed, and in what order, is
  decided by later changes that touch them.

## Out of scope

- Splitting or renaming any existing skill.
- Changing slash commands, or the external skills `orca-cli`,
  `orca-computer-use` and `orchestration`.
- Choosing families for existing skills.
