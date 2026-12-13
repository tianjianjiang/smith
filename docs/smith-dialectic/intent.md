# Intent: smith-dialectic serves a subagent that cannot ask

## Problem

`smith-dialectic/SKILL.md` is written for an interview: it asks one question,
waits for the user's answer, and confirms scope with the user first. A
subagent that a main thread spawns with this skill and a written plan cannot
ask the user, and it cannot know which questions the conversation has already
settled. Every step of the skill that asks, waits or confirms therefore has
no meaning for it. What such a subagent does instead is not stated: it can
stop and wait for an answer that never comes, or return a closing question
that blocks the main thread.

## Proposed outcome

- `smith-dialectic/SKILL.md` has a section "Subagent Mode". A subagent given
  a written plan runs no interview and asks nobody. It returns the
  assumptions the plan rests on, each with evidence, what breaks if it is
  wrong and a confidence, and the questions in dependency order, each with a
  recommended answer and the step of the plan the answer changes.
- The Interview Protocol opens with one sentence that sends such a subagent
  to that section, and "Before You Finish" does the same.
- A user who asks to be grilled still gets the interview, one question at a
  time.
- Two behaviour eval cases under `evals/smith-dialectic/SKILL.md/` protect
  the manual interview and check the new behaviour.

## Affected users and systems

- A main thread that spawns a subagent with `smith-dialectic`, and the
  subagent.
- A user who asks an agent to grill a plan.
- `smith-dialectic/SKILL.md` and `evals/smith-dialectic/SKILL.md/`.

## Constraints

- The skill is general: it names no harness, tool or product; agent-specific
  content belongs to the skill of that agent.
- It restates nothing that an always-loaded skill already says
  (`smith-guidance/SKILL.md` "A decision carries its full conditions",
  `smith-subagents/SKILL.md`).
- No anchor, no pointer and no lock file: only `smith-axiom-*` skills hold
  anchors and pointers (`smith-axiom-identifier/SKILL.md` "Anchor" and
  "Pointer"), so the skill names the section in words.
- No test that only greps the skill's text (`docs/tools/test/plan.md`).
- No paid or live eval run for this change.

## Open questions

None.

## Out of scope

- The branch `feat/dialectic-subagent-mode` carried more than this unit
  (an anchor lock file and its script, behaviour-eval runner commits, an
  anchor case). Those are not shipped; the accepted anchor rule needs no
  lock file.
- Its shell test `dialectic-subagent-mode.test.sh` is not ported. It found
  the section by an anchor, found the section that cites it, and required
  GitHub links to be commit-pinned, all by text. It checks no script, so it
  is a wording test, which this repository no longer adds.
- Two of the branch's three rewordings of the interview steps (a single
  question in one sentence with one question mark; the reply ends after the
  question and its recommended answer). `smith-guidance/SKILL.md` already
  states one decision per turn and that a reply answers only the question it
  was given.
- Anything about the retired Ralph loop.
