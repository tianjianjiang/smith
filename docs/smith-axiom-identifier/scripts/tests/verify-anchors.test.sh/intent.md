# Intent: the verify-anchors test writes no broken-pipe noise

## Problem

A continuous-integration run of `smith-axiom-identifier/scripts/tests/verify-anchors.test.sh`
logged `verify-anchors.test.sh: line 433: printf: Broken pipe` and still
passed. The test feeds text to `grep -q` through `printf '%s\n' "$var" | grep -q ...`.
`grep -q` stops at its first match, so the writer can find the pipe closed and
the shell prints a write error. The noise reaches the CI log and hides real
messages.

## Proposed outcome

The test prints no write error from any `printf` that feeds `grep -q`, and its
verdicts do not change.

## Affected users and systems

- Maintainers who read the CI log of this test.
- `smith-axiom-identifier/scripts/tests/verify-anchors.test.sh` only.

## Constraints

- The pass or fail result of every existing check stays as it is.
- The form follows the one already used for the same noise in
  `smith-ctx-claude/scripts/lib-context.sh` (see
  `docs/smith-ctx-claude/scripts/lib-context.sh/adr/2026-12-06-silence-hash-writer.md`).

## Open questions

None.

## Out of scope

- The second broken pipe in the same CI run, in
  `smith-ctx-claude/scripts/lib-context.sh`: that file already has the fix.
- The claim that the hash covers both raw bytes and a canonical form. The
  repository does not say so: `smith-axiom-identifier/SKILL.md` ("Hash
  Canonical Form": "no whitespace or line-ending normalisation"),
  `smith-axiom-identifier/scripts/verify-anchors.sh` (`canonical_section`
  prints each line as read) and
  `docs/smith-axiom-identifier/adr/2026-12-03-hash-canonical-form.md` all say
  raw bytes; "canonical form" is the name of the section, not a second rule.
  Nothing to change.
