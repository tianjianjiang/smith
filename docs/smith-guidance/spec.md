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

## 2026-12-07: decided wording of seven rules

Each scenario is carried out by the Proof command of `plan.md` with the
same number.

### §reads-sections

**EARS**: `smith-guidance/SKILL.md` shall state that a proposed change, and
every claim it makes about a file, rests on the text of the sections it
cites, as read, not as recalled or skimmed, and shall not contain "never
assume their contents".

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 1 searches for the sentence and for the old clause
- Then it prints the sentence once and nothing for the old clause

### §style-and-posture

**EARS**: `smith-guidance/SKILL.md` shall tell the reader to follow the
existing style of what is edited, and shall not contain "still point out
problems you notice".

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 2 searches for the line and for the old clause
- Then it prints the line once and nothing for the old clause

### §cites-evidence

**EARS**: `smith-guidance/SKILL.md` shall state that a recommendation that
depends on current practice cites the latest evidence found and the
strongest, a primary source ranking above a secondary one, each cited with
what it shows when they are two sources, and otherwise states that no source
was checked.

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 3 searches for the opening of the sentence and for
  "When you can browse"
- Then it prints one line and nothing for the old text

### §report-contents

**EARS**: `smith-guidance/SKILL.md` shall state that a report gives its
result with the method and coverage behind it, and with any deviation from
the recorded protocol, and shall keep the rules on recorded decisions and on
the check that ran.

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 4 searches for the sentence and for the two kept rules
- Then it prints the sentence once and one line for each kept rule

### §change-ownership

**EARS**: `smith-guidance/SKILL.md` shall state that a proposed change to
something others use or own names what depends on it and the owner and
purpose of a shared or production resource, each with the evidence URL of
the search that found it, that the reply asks the user when the search
finds no owner or purpose, and that access does not make a resource
changeable.

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 5 searches for the sentence and for "Reaching it never
  makes it yours"
- Then it prints the sentence once and nothing for the old text

### §draft-in-reply

**EARS**: `smith-guidance/SKILL.md` shall say "Show the drafted rule in the
same reply" and shall not say "Draft it and show it the same turn".

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 6 searches for both
- Then it prints one line for the first and nothing for the second

### §flags-unexpected

**EARS**: `smith-guidance/SKILL.md` shall state that empty results and
results that contradict a stated pass condition, a control check, or an
earlier measurement of the same quantity are flagged, and shall not contain
"unexpected results".

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 7 searches for both
- Then it prints one line for the first and nothing for the second

## 2026-12-13: example in a decision request, scope of a reply

Each scenario is carried out by the Proof command of `plan.md` with the
same number.

### §example-bullet

**EARS**: The list under "A decision carries its full conditions" in
`smith-guidance/SKILL.md` shall end with the bullet "A concrete example or
quote of the subject".

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 1 searches for the bullet and the two lines after it
- Then it exits 0: the line of §reply-scope follows the bullet

### §reply-scope

**EARS**: The line directly after that list shall read "A reply answers
only the question it was given, at that question's scope."

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 2 searches for the line and the two lines after it
- Then it exits 0: "**Ask or decide:**" follows the line
