# Intent: smith-axiom-objective, the objective specification and the stopping rule

## Problem

Two general rules sit inside one review skill. `smith-review/SKILL.md` step 0
asks for a change's definition of done before round 1, and step 5 says when a
review loop stops and what it does when it cannot. Both hold for any process
and any loop, but only a skill that is loaded during a review holds them.
Other skills that finish a piece of work or run a loop (`smith-gh-pr`,
`smith-ship`, `smith-preflight`, `smith-automation`) refer to them by step
number, which the pointer rule of `smith-axiom-identifier` does not accept.

The repository also has three things that each state a bar for "done" without
saying how they relate: the quality gates of `smith-dev`, the criteria of one
change, and the `plan.md` section of the SDLC skill.

## Proposed outcome

- One new member of the smith-axiom family, `smith-axiom-objective`, holds the
  general rules in ontology terms: what an objective specification is and when
  a process is done, and what a stopping rule checks and what a loop does when
  it ends unmet. It is always loaded, like every member.
- Three layers: the member holds only the general statements; `smith-dev`
  "Pre-PR Quality Gates" stays the concrete bar shared by every change;
  `smith-review` step 0 holds a change's own criteria.
- `smith-review` and `smith-sdlc` point to the anchors. `smith-sdlc` maps the
  general concepts to its files.
- Every place that lists the always-loaded skills lists the new member.

## Affected users and systems

- Agents that load the always-loaded skills at the start of a session: one
  more skill.
- Anyone who reads or edits `smith-review/SKILL.md` or `smith-sdlc/SKILL.md`.
- `smith-axiom-identifier/scripts/verify-anchors.sh`, which checks two more
  anchors and more pointers.

## Constraints

- Only general statements enter a smith-axiom member (family rule in
  `docs/smith-axiom-identifier/adr/2026-12-03-axiom-family-name.md`), worded
  in ontology terms; methodology and review words stay in lower skills.
- Names come from an established ontology or from the skill's own text; none
  is invented.
- The anchors stay at v0.1.0 until the skill's first merge.
- The objective definition of skill atomization stays deferred; it is
  reopened only for this member.

## Open questions

None. A deferral of a Required finding is the user changing the work item's own criteria; the shared bar is never deferred ([2026-12-11-user-owns-criteria](adr/2026-12-11-user-owns-criteria.md)).

## Out of scope

- Rewriting the references to "step 0" and "step 5" of `smith-review` in
  `smith-gh-pr`, `smith-ship`, `smith-automation` and `smith-preflight`; they
  stay valid because both steps remain in `smith-review`.
- A round limit, or a minimum number of rounds, for `/smith-review`; see
  `docs/smith-review/adr/2026-12-06-convergence-criteria.md`.
- Editing `smith-guidance/SKILL.md`, `smith-dev/SKILL.md` or
  `smith-ralph/SKILL.md`. The lines of `smith-guidance` that say to report
  done only after verification overlap the member and are left for a later
  change.

## 2026-12-13: a default round limit

### Problem

The "Stopping Rule" section says a round limit is a parameter of the loop,
so a loop that names no limit has none.

### Proposed outcome

- The section gives a default of three, which a loop replaces only by
  stating another; the decision is
  `adr/2026-12-13-default-round-limit.md`.
- The anchor takes the MINOR version v0.2.0 and every pointer to it takes
  the new id.

### Consequences

- The review loop of `smith-review/SKILL.md` takes the default limit of
  three rounds, because its step 5 points to the stopping rule. A review
  with a Critical or Required finding still open after round three stops
  non-converged and goes to the user. `smith-review/SKILL.md` is not
  changed.

### Out of scope

- A round limit for `/smith-review` itself other than the default; see
  `docs/smith-review/adr/2026-12-06-convergence-criteria.md`.

## 2026-12-13: the done-and-flag sentence

### Problem

`smith-guidance/SKILL.md` holds the bullet "Report done only after
verification; flag empty results and results that contradict a stated pass
condition, a control check, or an earlier measurement of the same
quantity". Its first half repeats the "Objective Specification" bullet
that a process is done only when its criteria are met. Its second half
says when a result does not show a criterion met, which belongs to the
same section.

### Proposed outcome

- The "Objective Specification" section gains one bullet, after the one on
  when a process is done: "An empty result, or a result that contradicts a
  stated pass condition, a control check or an earlier measurement of the
  same quantity, does not show a criterion met; flag it".
- The bullet leaves `smith-guidance/SKILL.md`, and nothing replaces it
  there.
- The anchor takes the MINOR version v0.2.0 and every pointer to it takes
  the new id; the decision is
  `adr/2026-12-13-done-and-flag-rule.md`.

### Consequences

- Both skills are always loaded, so every session reads the sentence once,
  now in the objective skill. `smith-guidance` shrinks and
  `smith-axiom-objective` grows by a few tokens; the token counts are in
  the pull request.

### Out of scope

- Any other bullet of "Close gaps — don't just disclose them" in
  `smith-guidance/SKILL.md`.
- The overlap note under "Out of scope" above is settled by this change.

## 2026-12-23: a fix that waits on a future event

### Problem

A fix can be applied and still have no effect until something later
happens. In one session, leftover data was reported as going away when a
background process runs, at a time nobody knew, and no follow-up check was
recorded. The user had to ask why nothing would look again. The "Stopping
Rule" section says when a loop is converged, but no rule says that such a
fix is not yet done, or what must be left behind so that someone checks
later.

### Proposed outcome

- The "Stopping Rule" section of `smith-axiom-objective/SKILL.md` gains one
  bullet: "A fix that waits on a later event stays open: record the check
  and what triggers it".
- `smith-checkpoint/SKILL.md` points to that section from its guidance on
  next steps and does not restate the rule.
- The rule names no store, tool or product, so it holds for any harness.
- The anchor of the section takes the MINOR version v0.3.0 and every pointer
  to it takes the new id. The decisions are in
  `adr/2026-12-22-future-event-rule-home.md` and
  `adr/2026-12-23-future-event-wording.md`.

### Affected users and systems

- Agents that report a fix: they record the check and its trigger when the
  fix waits on a later event.
- The users who read those reports: the later check no longer depends on
  their asking.
- `smith-axiom-identifier/scripts/verify-anchors.sh`, which checks the new
  anchor and the pointers.

### Constraints

- General wording only (OB-5); the case of the session is an example in the
  ADR and names no system of the user.
- The rule has one home; other skills point to it.
- The member stays under 2000 tokens (OB-10).

### Open questions

None.

### Out of scope

- A mechanism that runs the check (a scheduled task or a hook):
  `smith-automation/SKILL.md` holds scheduling primitives, and this change
  only requires that the check and its trigger be recorded.
- A change to the format of a checkpoint body beyond the pointer.
