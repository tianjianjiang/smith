# Intent: descriptive and meaningful phrases, DAMP, over DRY in smith-tests

## Problem

`smith-tests/SKILL.md` says what to test, where tests live and when to
run them, and says nothing about repetition inside tests. `smith-principles/SKILL.md`
has DRY as a principle of every task, so an agent that writes tests applies
DRY to them and moves each fixture and expected value into a shared helper.
A reader of such a case then follows the helper to learn what the case
expects, and a defect in the helper changes many cases at once.

The skill needs one rule that says when duplication in a test is
acceptable. The rule must not forbid shared helpers: the repository keeps
them, in `tools/test/helpers/`, and many tests use them.

## Proposed outcome

- `smith-tests/SKILL.md` carries one rule under "CRITICAL" that prefers
  descriptive and meaningful phrases, DAMP, over DRY in tests, and says
  that duplication in a test is acceptable when it makes the test simpler
  and clearer. This is the condition of the source cited in the ADR.
- The rule is one line, with no parenthesis and no anthropomorphic
  wording, and it says nothing about helpers.
- The source for DAMP is cited in `adr/2026-12-06-damp-over-dry.md`, not in
  the rule.

## Affected users and systems

- Every session that writes or reviews a test and loads `smith-tests`.
- Authors of tests, who keep their shared helpers.

## Constraints

- The change is its own pull request and touches only `smith-tests/SKILL.md`
  besides these documents.
- `smith-principles/SKILL.md` is not changed by this pull request. Its
  DRY Check says each piece of knowledge has one representation; the
  rule makes test values an exception, as the ADR states.
- `smith-tests/SKILL.md` is loaded on every test task; the rule is one
  line.

## Open questions

- Confirm the wording of the rule. No confirmation is recorded; the ADR
  stays `proposed`.
- Should `smith-principles/SKILL.md` carry a Not line to its DRY entry for
  test values? It is not added here because it is another skill.
- A draft rule, "load the test skills and name the subject under evaluation
  before changing a test or eval", has no recorded approval and is not
  added here. Decide whether it becomes a rule, and in which skill.

## Out of scope

- The draft rule on loading the test skills and naming the subject under
  evaluation, for the reason under "Open questions". No rule covers it at
  `origin/main`; the check is in `plan.md`, "Proof".
- Any change to existing tests or helpers, and to `tools/test/helpers/`.
- Any change to `smith-principles/SKILL.md`, see "Constraints".
- Premise check of the DAMP item: `smith-tests/SKILL.md` at `origin/main`
  has no line on DAMP, DRY or helpers, so no existing rule covers it; the
  check is in `plan.md`, "Proof".
