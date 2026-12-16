# Intent: an intent carries no technical detail

## Problem

Stage 1 of the SDLC skill says what an intent holds: problem, proposed
outcome, affected users and systems, constraints and open questions. It
does not say what stays out. An intent that names files, code or commands
is read by the product owner, who accepts or rejects it, as a design, and
the choice of mechanism is made before the design stage begins.

## Proposed outcome

- Stage 1 of the SDLC skill holds a rule: the intent states the problem,
  the outcome and their limits in the words of the people affected, and
  names no file, code, command or mechanism.
- The rule says where the excluded content goes: design to the
  specification, evidence to a regression test or an evaluation. This
  agrees with the skill's artifact chain, where the specification holds
  requirements and design and the test stage holds the tests and
  evaluations.

## Affected users and systems

- Originators and product owners, who write and accept an intent.
- Agents that write an intent by following the SDLC skill.

## Constraints

- Two sentences are added to Stage 1; no other part of the skill changes.
- The rule has no parenthetical example list.
- No existing intent is rewritten by this change.

## Open questions

- Last sentence of the rule. Chosen without a ruling: evidence goes to a
  regression test or an evaluation, and design goes to the specification.
  Not chosen: both go to the specification. The chosen one is kept because
  the skill sends design to the specification and tests and evaluations to
  the test stage, and says nowhere that the specification holds evidence.
  The owner may rule otherwise.
- Stage 1 also asks for affected systems and constraints. May an intent
  name an affected system or an existing constraint, and what counts as a
  mechanism? The rule keeps its first sentence as drafted; the reading
  taken here is that the people affected name systems in their own words.
- Evidence that is not a test, such as a log line, a count or a
  measurement, has no stated home in the skill's stages.

## Out of scope

- A proposal for layering the SDLC artifacts, kept in a note outside this
  repository. The repository holds no text of it, so it stays an open
  owner decision and this change neither takes nor records it.
- A test of the rule's wording; the checks are the proof commands of the
  plan.
- Rewording any other stage of the skill.

## 2026-12-10: the home of intent.md is the mirrored path

### Problem

Stage 1 of `smith-sdlc/SKILL.md` says that `intent.md` lives in "an
`intent/` folder in the product repo for a single product; a directory in
a monorepo; a dedicated intent repo only when intent spans many
repositories". The repository does not do this: every `intent.md` sits at
the mirrored path of its subject under `docs/`, beside the `spec.md`,
`plan.md` and `adr/` of the same subject. The skill therefore sends a
reader to a home that no intent of this repository has.

### Proposed outcome

- The home sentence of Stage 1 names the mirrored path of the subject,
  `docs/«mirrored path»/`, as the home of `intent.md`.
- The sentence names no `intent/` folder, no monorepo directory and no
  intent repository.

### Affected users and systems

- Originators and product owners, who file an intent.
- Agents that write an intent by following the SDLC skill.

### Constraints

- Only the home sentence changes; no other sentence of the skill changes.
- No existing `intent.md` moves: each already sits at its mirrored path.

### Open questions

- The sentence gives one home, the subject's repository path under
  `docs/`. An intent that spans several repositories, or whose subject has
  no path of its own, is not covered, and the earlier sentence gave the
  first of these a dedicated repository. Which home such an intent takes is
  not decided here.

### Out of scope

- Moving any document: the home sentence also names the folder that holds
  `spec.md`, `plan.md` and `adr/`, and each of them already sits there.

## 2026-12-11: the general concepts of "done" map to the SDLC files

### Problem

`smith-sdlc/SKILL.md` says what `intent.md`, `spec.md` and `plan.md` hold but not which of them states what counts as done. The repository's `plan.md` files end with a "Definition of done" section that the skill does not list among the `plan.md` headings, and the criteria of one work item (its success criteria and its acceptance scenarios) have no named place. The general rule now lives in `smith-axiom-objective/SKILL.md`.

### Proposed outcome

- The skill maps each general concept to a file: the shared bar to the `plan.md` section "Definition of done", a work item's own criteria to `intent.md` and `spec.md`, the evidence that they are met to `plan.md` "Proof".
- The list of `plan.md` headings includes "Definition of done".

### Affected users and systems

- Agents and authors who write `plan.md`, `spec.md` and `intent.md` by following the SDLC skill.

### Constraints

- The mapping points to the anchor and does not restate the general rule.
- The playbook's own template headings stay verbatim; the extra heading is smith's addition.

### Open questions

None.

### Out of scope

- A rule for the content of the "Definition of done" section beyond naming its sources and not restating them.

## 2026-12-16: each criterion stands on its own and cites an anchor where it must rely on another

### Problem

A success criterion of `intent.md` or a requirement of `spec.md` that says "below" or "the same condition" cannot be read, accepted or tested alone: the reader must find the item it leans on, and a reorder or an edit of that item silently changes its meaning. The skill says what the criteria of a work item are, but not how one criterion may relate to another.

### Proposed outcome

- Each criterion and each requirement states a short condition in its own words.
- Where it must rely on another item's definition, it cites that item by a permanent anchor, the item has a heading of its own, and no two items cite each other.
- The skill says this in one bullet of the section "Objective Specification in the Chain", after the bullet that names a work item's own criteria.

### Affected users and systems

- Originators and product owners, who write and accept criteria.
- Agents that write `intent.md` and `spec.md` by following the SDLC skill.

### Constraints

- The wording of the bullet is the owner's approved text and changes only with the owner's yes.
- One bullet is added; no other part of the skill changes.
- No existing `intent.md` or `spec.md` is rewritten by this change.

### Open questions

- The bullet forbids two items citing each other. It does not say whether a cycle through three or more items is allowed. The approved wording is kept as it is.

### Out of scope

- A test of the bullet's wording; the checks are the proof commands of the plan.
- Rewording any other bullet or section of the skill.
