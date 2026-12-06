# Descriptive and meaningful phrases, DAMP, over DRY in smith-tests — Spec (the contract)

> The why is in `intent.md`; the order of work is in `plan.md`; the
> decision is in `adr/`. The rule lives in "CRITICAL" of
> `smith-tests/SKILL.md`. Each scenario is carried out by the matching
> command under "Proof" in `plan.md`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §damp-rule

**EARS**: The "CRITICAL" list of `smith-tests/SKILL.md` shall hold one
bullet, on one line, that begins `Prefer descriptive and meaningful
phrases, DAMP, over DRY in tests`.

**GWT**:
- Given `smith-tests/SKILL.md`
- When the lines of "CRITICAL" that begin `- Prefer descriptive and
  meaningful phrases, DAMP, over DRY in tests` are counted
- Then the count is 1

## §duplication-condition

**EARS**: The DAMP bullet shall say that duplication in a test is
acceptable when it makes the test simpler and clearer, and no more.

**GWT**:
- Given the DAMP bullet
- When it is read
- Then it ends with "duplication in a test is acceptable when it makes the
  test simpler and clearer" and holds no word of "every", "must", "even
  when"

## §helpers-silent

**EARS**: The DAMP bullet shall not mention helpers.

**GWT**:
- Given the DAMP bullet
- When it is searched for "helper"
- Then there is no match, so the helpers of `tools/test/helpers/` stay
  allowed

## §plain-wording

**EARS**: The DAMP bullet shall hold no parenthesis and no "e.g.".

**GWT**:
- Given the DAMP bullet
- When it is searched for `(` and `e.g.`
- Then neither is found
