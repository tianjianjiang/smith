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
