# smith-standards locator pointer — Spec (the contract)

> The why is in `intent.md`; the order of work is in `plan.md`. The test is
> `smith-standards/scripts/tests/locator-pointer.test.sh`; the rule is the
> bullet "Name any referenced work in full on first use" in
> `smith-standards/SKILL.md`. The pointer form, the notice line and the
> anchors are defined by `smith-axiom-identifier/SKILL.md`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §pointer-notice

**EARS**: `smith-standards/SKILL.md` shall carry the pointer notice line of
`smith-axiom-identifier/SKILL.md` ("Missing Anchor") exactly once, above
its first pointer.

**GWT**:
- Given `smith-standards/SKILL.md`
- When the test counts the notice line and compares its line number with
  the first line holding `@smith-axiom-identifier/SKILL.md#`
- Then the line occurs once and above that pointer; the test fails otherwise

## §locator-pointer

**EARS**: The bullet "Name any referenced work in full on first use" shall
give the locator form as a pointer to the `locator` anchor of
`smith-axiom-identifier/SKILL.md`, and shall not restate the locator rule.

**GWT**:
- Given the bullet's text
- When the test reads it
- Then it holds a pointer to an anchor id that starts with `locator-v` and
  holds none of the phrases "a URL or a file path only" and "no date and
  no issue"

## §anchors-hold

**EARS**: While `smith-standards/SKILL.md` holds a pointer, the anchor check
of `smith-axiom-identifier` shall report no problem for the repository.

**GWT**:
- Given the repository at the change
- When the test runs `sh smith-axiom-identifier/scripts/verify-anchors.sh`
- Then it exits 0; a pointer with a wrong hash makes it exit 1 and the
  test fail
