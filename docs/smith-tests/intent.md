# Intent: descriptive and meaningful phrases, DAMP, over DRY in smith-tests

## Problem

`smith-tests/SKILL.md` says what to test, where tests live and when to
run them, and says nothing about repetition inside tests. `smith-principles/SKILL.md`
has DRY as a principle of every task, so an agent that writes tests applies
DRY to them and moves each fixture and expected value into a shared helper.
A reader of such a case then follows the helper to learn what the case
expects, and a defect in the helper changes many cases at once.

The skill needs one rule that says when duplication in a test is
acceptable.

## Proposed outcome

- `smith-tests/SKILL.md` carries one rule under "CRITICAL", worded as in
  `adr/2026-12-06-damp-over-dry.md`: tests prefer descriptive and
  meaningful phrases (DAMP) over DRY.
- The exception lives only in `smith-tests`; the source for DAMP is cited
  in the ADR, not in the rule.

## Affected users and systems

- Every session that writes or reviews a test and loads `smith-tests`.
- Authors of tests, who keep their shared helpers.

## Constraints

- The change is its own pull request and touches only `smith-tests/SKILL.md`
  besides these documents.
- `smith-principles/SKILL.md` is not changed by this pull request. Its
  DRY Check says each piece of knowledge has one representation; the
  rule is an exception for tests and lives in `smith-tests` only.
- `smith-tests/SKILL.md` is loaded on every test task; the rule is one
  line.

## Open questions

None.

## Out of scope

- A rule to load the test skills and name the subject under evaluation
  before changing a test or an evaluation. It is not written: tests and
  evaluations are different, so `smith-tests` is not widened to
  evaluations.
- Any change to existing tests or helpers, and to `tools/test/helpers/`.
- A Not line for tests in the DRY entry of `smith-principles/SKILL.md`.

## 2026-12-10: the subagent tool is named Agent

### Problem

The text of this skill names the tool that spawns a subagent in Claude Code by a name that the vendor's tools reference does not give it (https://code.claude.com/docs/en/tools-reference.md, retrieved 2026-12-10). A reader who looks for the tool by that name finds none.

### Proposed outcome

The text names the tool as the vendor's tools reference does.

### Affected users and systems

Agents and readers who follow this skill to start a subagent.

### Constraints

Only the tool name changes. A word that means a task list or an ordinary task stays.

### Open questions

None.

### Out of scope

Other places that name the tool, and the evaluation case prompt that holds a user's words and states no fact the skill must match.

## 2026-12-09: loops point to the objective anchors

### Problem

Skills that own an iterative loop restate when the loop is done and when
it stops. `smith-tests/SKILL.md` and `smith-validation/SKILL.md` say
"iterate until `<promise>…</promise>`", and `smith-checkpoint/SKILL.md`
item 5 ends its audit rounds by its own condition.
`smith-axiom-objective/SKILL.md` now holds both rules, as the anchors
`objective-specification` and `stopping-rule`, so each restatement can
drift from them.

### Proposed outcome

- `smith-tests`, `smith-validation` and `smith-checkpoint` point to those
  two anchors in the pointer form of `smith-axiom-identifier/SKILL.md`,
  carry its notice line once, and keep only what is theirs: what one round
  is and what a round checks. The round limit is the default of the
  stopping rule unless a loop states another.
- `smith-guidance`, `smith-review`, `smith-sdlc`, `smith-ralph` and
  `smith-axiom-objective` are not changed.
- The decision is `adr/2026-12-09-loop-pointers.md`.

### Affected users and systems

- Sessions that run a test-and-fix loop, a debugging loop or the
  checkpoint audit.

### Constraints

- A round limit is a parameter of the loop that uses the rule; unless the
  loop states another, it is three (`smith-axiom-objective/SKILL.md`,
  `docs/smith-axiom-objective/adr/2026-12-13-default-round-limit.md`).
- A script that runs a loop takes the round limit as a parameter with a
  default, stops and reports at it as non-converged, and a test proves it.
- Only these three skills, their tests and these documents change.

### Open questions

None.

Answered 2026-12-13: `smith-checkpoint/SKILL.md` item 5 lets the audit end
before round three when a round returns nothing to change. The owner kept
it: three rounds is a limit, and a round in which neither checker returns
anything to change ends the audit early, which agrees with the stopping
rule. No skill text changes.

### Out of scope

- Citations of `smith-review` step 0 in `smith-gh-pr/SKILL.md`,
  `smith-ship/SKILL.md` and `smith-gh-pr/references/REVIEW-WORKFLOW.md`:
  they cite review labels and a later batch handles them. Citations of
  step 5 "Converge" there also stay.
- Loops that already point to `smith-review`: `smith-subagents/SKILL.md`
  "Multi-Round Review Discipline".
- `smith-skills/SKILL.md`: it names `smith-skills/scripts/behaviour-eval.mjs`
  and runs no loop of fix rounds; `behaviour-eval.mjs` already takes
  `--iterations` with a default and stops after that many.
- `smith-ralph`: retired by a separate change. Its sections, and the
  "Ralph Loop Integration" sections of `smith-dev`, `smith-git` and
  `smith-serena`, stay as they are.
- `smith-sdlc/SKILL.md` "Stage 4": a summary of an outside playbook that
  names "2-3 iterate rounds" for a UI mock.
- Scripts: none runs a loop of fix rounds, so none changes.
