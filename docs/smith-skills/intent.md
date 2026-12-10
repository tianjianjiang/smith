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

## Description rule (2026-12-06)

### Problem

The rule for a skill's `description` in `smith-skills/SKILL.md` asks for a
noun phrase that says what the skill is, then every condition for using it.
A description written that way repeats the skill's name, summarizes its
steps, and lists commands or tools instead of the situations that must
trigger the skill. Agents load a skill by its `description`, so noise there
costs triggering precision.

### Proposed outcome

- The rule asks for a coherent, concise and precise description: what the
  skill covers, without repeating its name or summarizing its steps, then
  each triggering case once, led by its defining trait in well-known terms
  rather than by the commands or tools involved.
- The sentence "Put the key use case first" stays, without the Claude Code reason; the reason moves to `smith-ctx-claude`, the skill of that agent.

### Affected users and systems

- Authors of smith skills, who follow `smith-skills/SKILL.md`.
- Agents that decide from a `description` whether to load a skill.

### Constraints

- Only the first half of the `description` bullet changes.
- The rule has no parenthetical example lists and no anthropomorphism.
- Existing descriptions change only when a change touches their skill.

### Open questions

- None. `when_to_use` is not adopted; the rule keeps the triggering cases
  in `description`.

### Out of scope

- Rewriting any existing skill's `description`.
- A check on description wording, which waits for the verify tool of
  `docs/tools/test/plan.md`.
- Whether the skill listing cuts the descriptions of `smith-tools` and
  `smith-typescript`: at `origin/main` both descriptions are one sentence
  of about 120 characters, far under the 1,536-character cap per entry that
  `smith-ctx-claude/SKILL.md` states, and the rule's change gives no cause to
  build anything for them.
- The rule's "say what the skill covers, then name each triggering case"
  and the kept "Put the key use case first" are not in conflict: the
  earlier text had the same order, and the key use case leads among the
  triggering cases.
- `skill-lint.mjs` requiring a "Use when" phrase: the rule does not forbid
  that phrase, so a description can meet both, and `skill-lint.mjs` is not
  a target of this change.
