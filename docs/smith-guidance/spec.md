# smith-guidance locator pointer — Spec (the contract)

> The why is in `intent.md`; the order of work is in `plan.md`. The Proof
> commands of `plan.md` for 2026-12-16 carry out the scenarios; the test that
> once did is gone. The rule is the first bullet of "Communication Standards" in `smith-guidance/SKILL.md`.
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

## 2026-12-13: decided rule texts

Each scenario is carried out by the Proof command of `plan.md` with the
same number.

### §source-statement

**EARS**: `smith-guidance/SKILL.md` shall state that a statement about a
rule quotes the rule's source line with its path:line, that a statement
about an outside system's behavior cites official documentation or an
issue tracker with the retrieval date or is marked unchecked, and that a
finding is checked against evidence that could disprove it before it is
reported.

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 1 searches for the statement
- Then it finds it once, and finds no "unverified — checking now"

### §no-source-says-so

**EARS**: The current-practice bullet shall end "When no source was
checked, it says so".

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 2 searches for the sentence and for "Otherwise it
  states"
- Then it finds the first once and the second not at all

### §no-validation-pointer-clause

**EARS**: The "Communication Standards" section shall hold no clause that
ends "load `@smith-validation/SKILL.md` first" and shall keep the sentence
"A report gives its result with the method and coverage behind it".

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 3 searches for the clause and the sentence
- Then it finds the sentence once and the clause not at all

### §no-harness-name

**EARS**: `smith-guidance/SKILL.md` shall hold no "ExitPlanMode", no "on
Claude Code" and no "the tool's equivalent".

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 4 searches for the three
- Then it finds none

### §measured-replies

**EARS**: The decision-conditions lead-in shall read "A reply puts at most
one decision to the user; each question and each record states:", and the
"Ask or decide" bullet shall read "Ask no question when …within the last
five replies".

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 5 searches for both and for "last ~5 turns" and
  "Ask one per turn"
- Then it finds each decided text once and the old texts not at all

### §payload-and-correction-rewrites

**EARS**: The payload bullet shall read "receive an explicit yes … one
item per reply … words that were not shown", and the general-corrections
lead-in shall read "if it applies to another task or repository".

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 6 searches for the new texts and for "unseen
  words" and "what you do in another task"
- Then it finds each new text once and the old texts not at all

## 2026-12-13: the done-and-flag bullet leaves

### §done-and-flag-removed

**EARS**: `smith-guidance/SKILL.md` shall not hold the bullet "Report done
only after verification; flag empty results …", and the other two bullets
of "Close gaps — don't just disclose them" shall stay as they are.

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 1 searches for the bullet's two phrases and for the
  two other bullets
- Then it finds the phrases not at all and each other bullet once
