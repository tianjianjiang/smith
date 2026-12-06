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

## 2026-12-07: erased and reworded rules

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.
Each scenario is carried out by the Proof command of `plan.md` with the
same number.

### §blank-lines-erased

**EARS**: `smith-standards/SKILL.md` shall not contain a rule on blank
lines between code blocks.

**GWT**:
- Given `smith-standards/SKILL.md`
- When Proof command 1 searches for "blank lines"
- Then it prints nothing

### §self-documenting-erased

**EARS**: `smith-standards/SKILL.md` shall not contain the line "Code must
be self-documenting", and shall keep the line "Add no inline comments to
code".

**GWT**:
- Given `smith-standards/SKILL.md`
- When Proof command 2 searches for the two lines
- Then it prints nothing for the first and one line for the second

### §comment-replaced

**EARS**: When code would need an inline comment, `smith-standards/SKILL.md`
shall tell the reader to change the code by naming or extraction instead,
in one sentence, and, in a second sentence, to ask the user how to make the
code self-explanatory when neither works.

**GWT**:
- Given `smith-standards/SKILL.md`
- When Proof command 3 searches for the two sentences and for "seems"
- Then it prints each sentence once and nothing for "seems"

### §names-state-content

**EARS**: `smith-standards/SKILL.md` shall state that names follow the
naming conventions of their language and state what the named thing holds
or does.

**GWT**:
- Given `smith-standards/SKILL.md`
- When Proof command 4 searches for the sentence and for "Use descriptive
  names"
- Then it prints the sentence once and nothing for the old line

### §output-check-named

**EARS**: `smith-standards/SKILL.md` shall state that before an output is
shown, every short form and code in it is checked against the rules of its
section.

**GWT**:
- Given `smith-standards/SKILL.md`
- When Proof command 5 searches for the sentence and for "rather than from
  memory"
- Then it prints the sentence once and nothing for the old wording

### §reminder-matches

**EARS**: The advisory reminder printed by
`smith-standards/scripts/inline-comment-lint.mjs` shall not tell the reader
that code must be self-documenting, and shall state the two sentences of the
inline-comment rule of `smith-standards/SKILL.md`.

**GWT**:
- Given `smith-standards/scripts/inline-comment-lint.mjs` and its test
- When Proof command 6 searches the script for "self-documenting", counts
  each of the two sentences in it, and runs the test
- Then the first search prints nothing, each sentence count is 1, and the
  test passes

## 2026-12-07: short forms and coined terms

Each scenario is carried out by the Proof command of `plan.md` with the
same number.

### §short-form-introduced

**EARS**: The section "Acronym and Shorthand Expansion" of
`smith-standards/SKILL.md` shall state that each short form is introduced in
the same output at its first use, full wording first and the short form
after it in parentheses, and shall not contain "Expand every short form you
introduced".

**GWT**:
- Given `smith-standards/SKILL.md`
- When Proof command 1 searches for the sentence and for the old bullet
- Then it prints the sentence once and nothing for the old bullet

### §outputs-listed

**EARS**: The section shall state that outputs include drafts and diagrams
inside a reply, planning files and every other file in the change, and
shall not contain the earlier scope paragraph.

**GWT**:
- Given `smith-standards/SKILL.md`
- When Proof command 2 searches for the sentence and for "These rules cover
  every output"
- Then it prints the sentence once and nothing for the old paragraph

### §coined-term

**EARS**: The section shall state that a term the field or the team already
uses is used instead of a coined one, and shall not contain the earlier
bullet on internal index codes.

**GWT**:
- Given `smith-standards/SKILL.md`
- When Proof command 3 searches for the sentence and for "internal index
  codes"
- Then it prints the sentence once and nothing for the old bullet

### §checklist-line

**EARS**: The closing checklist of `smith-standards/SKILL.md` shall not
contain a line on short forms, and shall be numbered 1 to 4.

**GWT**:
- Given `smith-standards/SKILL.md`
- When Proof command 4 prints the numbered lines after "Before committing
  or sending"
- Then four lines numbered 1 to 4 are printed and the search for
  "Shorthand you introduced" prints nothing

### §other-rules-kept

**EARS**: The rules on standing terms, unplaceable terms, identifiers,
referenced works, standing terms leaving the repository, unknown
expansions, the check before an output is shown and the glossary shall
stay.

**GWT**:
- Given `smith-standards/SKILL.md`
- When Proof command 5 counts the lines that start each of these rules
- Then each count is 1
