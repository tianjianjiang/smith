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
