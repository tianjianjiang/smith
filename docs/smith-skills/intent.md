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

## Quality assurance for a skill change (2026-12-13)

### Problem

`smith-skills/SKILL.md` ends its "Related" section with two lines that say
behaviour evals live in a skill's own `evals/` folder and that
`smith-skills/scripts/behaviour-eval.mjs` runs them. Behaviour-eval cases
moved to `evals/«skill»/SKILL.md/`, so the lines name a folder the runner no
longer reads, and `smith-skills/scripts/README.md` makes the same claim.
Beyond that, no skill says how a change to a skill is checked: an author can
edit a `SKILL.md`, its `description`, or a script that a skill tells agents
to run without any check that the change does what it was for, or that it
keeps what the skill did before. `smith-tests` sends every change to the
pytest rules, which do not fit a skill.

### Proposed outcome

- `smith-skills/SKILL.md` gains a section "Quality Assurance for a Skill
  Change" in place of the two "Related" lines. It states, by kind of change:
  a behaviour eval for body text, in the order protect, fail, change, with
  the goal and regression rules; the trigger evaluation for a `description`;
  a shell test at the mirrored path under `tests/` for a script or hook.
- The section points to the objective specification and stopping rule of
  `smith-axiom-objective` for the general parts of its loop, and states
  only what is specific to a skill change.
- `smith-tests/SKILL.md` has one line that sends a change to a `SKILL.md`,
  or to a script or hook a skill tells agents to run, to that section.
- `smith-skills/scripts/README.md` names the case home that exists.
- One behaviour-eval case checks that an agent asked to change a skill
  follows the section.

### Affected users and systems

- Authors of skill changes, who follow `smith-skills/SKILL.md` and
  `smith-tests/SKILL.md`.
- `evals/smith-skills/SKILL.md/`, which gets its first behaviour-eval file.

### Constraints

- Neither `smith-skills/SKILL.md` nor `smith-tests/SKILL.md` is always
  loaded; their size change is measured.
- The section uses general wording, bullet lists, no parenthetical example
  lists and no anthropomorphism.
- It adds no mention of Ralph.
- No paid or live behaviour-eval run is part of this change.

### Open questions

- None.

### Out of scope

- The anchor lock and its tests, and the case `cited-section-gets-anchor`:
  they test a lock that `docs/smith-axiom-identifier/adr/2026-12-03-hash-in-anchor.md`
  rejects.
- The behaviour-eval runner, already in `origin/main` and covered by
  `docs/smith-skills/scripts/behaviour-eval.mjs/`.
- Behaviour-eval cases for `smith-guidance`: none exist at `origin/main`
  (`evals/smith-guidance/SKILL.md/` holds only `skill-trigger.json`); the
  new case has the agent write one.
- A test that greps the documents for the section's wording, which
  `docs/tools/test/` practice does not allow; the Proof commands of
  `plan.md` are the check.

## Rule-conflict reference (2026-12-13)

### Problem

An author who writes or changes a skill, a rule file or an instruction file
sometimes finds that it disagrees with another written rule. No skill says
how to reconcile the two. An unmerged branch,
`docs/rule-conflicts-procedure`, holds a method for it, written as a
procedure of `smith-guidance` that an agent follows at run time. The
always-loaded `smith-guidance` already says "Ask instead of assuming" and
the decided rule texts already settle a run-time case, so a second run-time
procedure would repeat them and add to a skill that every session loads.

### Proposed outcome

- `smith-skills/references/RULE-CONFLICTS.md` holds the method for an
  author: reconcile first (list, confirm the conflict is real, trace each
  rule to its source and its Why, generate candidates), then decide
  (recorded precedence, frozen text, one written outcome), with a worked
  example and the sources of the method.
- `smith-skills/SKILL.md` has one line under "Related" that sends an author
  with two disagreeing rules to the reference.
- Nothing in `smith-guidance` or any other always-loaded skill changes.
- One behaviour-eval case, `disagreeing-rules-reference`, checks that an
  agent asked to add a rule that disagrees with a written one opens the
  reference and lists the conflict before changing either text.

### Affected users and systems

- Authors of skills, rule files and instruction files, who follow
  `smith-skills/SKILL.md`.
- `smith-skills/SKILL.md`, whose size grows by the one line; the size is
  measured.

### Constraints

- The reference restates no rule that an always-loaded skill holds: it
  points to `smith-guidance` and `smith-axiom-identifier` as whole skills.
- Every source link resolves at its pinned commit and says what its line
  claims.
- No mention of Ralph and no harness name in the reference.
- The wording of the reference and of the line is shown to the owner before
  the first push.

### Open questions

- None. The section "Quality Assurance for a Skill Change" names no
  exemption, so the added line carries a behaviour-eval case, not run here.

### Out of scope

- A runtime procedure for an agent that meets two rules while working: the
  owner ruled none is built.
- The conflict check that finds a rule held in two places: it waits for the
  skill atomization.
- The two behaviour cases of the branch: they evaluate the run-time
  procedure that is not built.
- A paid run of the new case.
- The branch's shell test: it only reads the reference's text, which
  `docs/tools/test/` practice does not allow; the Proof commands of
  `plan.md` are the check.
- A source of the branch's list that the author-facing steps no longer use
  (the review-step rule of BMAD Method and the doubt-driven skill of
  agent-skills): dropped with the steps they supported.
