# smith-guidance locator pointer — Spec (the contract)

> The why is in `intent.md`; the order of work is in `plan.md`. The test is
> `smith-guidance/scripts/tests/locator-pointer.test.sh`; the rule is the
> first bullet of "Communication Standards" in `smith-guidance/SKILL.md`.
> The pointer form, the notice line and the anchors are defined by
> `smith-axiom-identifier/SKILL.md`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §pointer-notice

**EARS**: `smith-guidance/SKILL.md` shall carry the pointer notice line of
`smith-axiom-identifier/SKILL.md` ("Missing Anchor") exactly once, above
its first pointer.

**GWT**:
- Given `smith-guidance/SKILL.md`
- When the test counts the notice line and compares its line number with
  the first line holding `@smith-axiom-identifier/SKILL.md#`
- Then the line occurs once and above that pointer; the test fails otherwise

## §locator-pointer

**EARS**: The first bullet of "Communication Standards" shall give the
locator form as a pointer to the `locator` anchor of
`smith-axiom-identifier/SKILL.md`, and shall not restate the locator rule.

**GWT**:
- Given the bullet's text
- When the test reads it
- Then it holds a pointer to an anchor id that starts with `locator-v` and
  holds none of the phrases "`path:line`" and "retrieval date"

## §anchors-hold

**EARS**: While `smith-guidance/SKILL.md` holds a pointer, the anchor check
of `smith-axiom-identifier` shall report no problem for the repository.

**GWT**:
- Given the repository at the change
- When the test runs `sh smith-axiom-identifier/scripts/verify-anchors.sh`
- Then it exits 0; a pointer with a wrong hash makes it exit 1 and the
  test fail

## 2026-12-07: anti-sycophancy unit

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.
The scenario is carried out by Proof command 1 of `plan.md`.

### §anti-sycophancy-unit

**EARS**: The section "Anti-Sycophancy" of `smith-guidance/SKILL.md` shall
hold exactly three rules: "A recommendation matches the evidence cited.",
"A user premise that the evidence contradicts is named, with that
evidence." and "The user's final decision is carried out.", and shall hold
none of the seven earlier lines.

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 1 prints the lines of the section and searches for
  each earlier line
- Then the three rules are printed and the search prints nothing

### §heading-kept

**EARS**: The heading "Anti-Sycophancy" shall stay, so that the skills that
name it keep a target.

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 2 searches for the heading
- Then it prints one line
