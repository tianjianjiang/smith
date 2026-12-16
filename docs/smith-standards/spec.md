# smith-standards locator pointer — Spec (the contract)

> The why is in `intent.md`; the order of work is in `plan.md`. The Proof
> commands of `plan.md` for 2026-12-16 carry out the scenarios; the test that
> once did is gone. The rule is the bullet "Name any referenced work in full on first use" in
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

Superseded by §comment-regenerated (2026-12-08).

**EARS**: When code would need an inline comment, `smith-standards/SKILL.md`
shall tell the reader to change the code by naming or extraction instead,
in one sentence, and, in a second sentence, to ask the user how to make the
code self-explanatory when neither works.

**GWT**:
- Given `smith-standards/SKILL.md`
- When Proof command 3 searches for the two sentences and for "seems"
- Then it prints each sentence once and nothing for "seems"

### §names-state-content

Superseded by §names-erased (2026-12-08).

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

Superseded by §reminder-decided (2026-12-08).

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

## 2026-12-08: the decided comment rule and its asset

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.
Scenarios 1 to 4 are carried out by the Proof command of `plan.md` with the
same number; the others by
`tests/smith-standards/scripts/inline-comment-lint.ast-grep.sh` and
`tests/smith-standards/scripts/inline-comment-lint.sh`.

### §comment-regenerated

**EARS**: `smith-standards/SKILL.md` "Inline Comments" shall state the three
sentences of the decided text on checking, regenerating and asking, shall
keep the line "Add no inline comments to code" and the allowed exception,
and shall not contain the two earlier lines.

**GWT**:
- Given `smith-standards/SKILL.md`
- When Proof command 1 searches for each decided sentence, for the kept
  lines and for the earlier lines
- Then each decided sentence and each kept line prints once and the earlier
  lines print nothing

### §names-erased

**EARS**: `smith-standards/SKILL.md` shall not contain the line "Names follow
the naming conventions of their language".

**GWT**:
- Given `smith-standards/SKILL.md`
- When Proof command 2 searches for the line
- Then it prints nothing

### §self-documenting-stays-erased

**EARS**: `smith-standards/SKILL.md` shall not contain the line "Code must be
self-documenting".

**GWT**:
- Given `smith-standards/SKILL.md`
- When Proof command 3 searches for the line
- Then it prints nothing

### §reminder-decided

**EARS**: The advisory reminder of `smith-standards/scripts/inline-comment-lint.mjs`
shall state the regenerate and ask sentences of the decided text and shall
not contain the two earlier lines.

**GWT**:
- Given the script and `tests/smith-standards/scripts/inline-comment-lint.sh`
- When Proof command 4 searches the script for the sentences and the earlier
  lines and runs the test
- Then each sentence prints once, the earlier lines print nothing and the
  test passes

### §asset-flags-comments

**EARS**: When a file in JavaScript, Python, Bash or YAML holds a comment,
`smith-standards/scripts/inline-comment-lint.ast-grep.yml` shall flag each
comment that is not a shebang or a directive of the language's own tools.

**GWT**:
- Given a file of each language with own-line, trailing and block comments
- When the test scans it with the rule file
- Then it reports one finding per comment, 4 for JavaScript and Python, 2 for
  Bash and YAML

### §asset-allows-directives

**EARS**: The rule file shall not flag a shebang, an eslint directive in
JavaScript, a noqa, type, pragma, pyright, ruff or fmt directive in Python,
or a shellcheck directive in Bash.

**GWT**:
- Given the shebang and directive lines of the fixtures
- When the test scans them
- Then it reports no finding for them

### §asset-silent-without-comments

**EARS**: When a file holds no comment, the rule file shall report nothing.

**GWT**:
- Given a file of each language without a comment
- When the test scans it
- Then it reports 0 findings

### §asset-documented

**EARS**: `smith-standards/references/HOOKS.md` shall state the ast-grep
version the rule file was tested with, the languages it covers and that it is
optional and run by no hook and no CI job, and `smith-standards/SKILL.md`
shall not name the tool.

**GWT**:
- Given the two files
- When Proof command 5 searches them
- Then HOOKS.md prints the version, languages and optional lines and SKILL.md
  prints nothing for "ast-grep"

## 2026-12-10: the comment-rule citation in HOOKS.md names a section

### §citation-by-section

**EARS**: The `inline-comment-lint` entry of
`smith-standards/references/HOOKS.md` shall cite the comment rule by the
section name "Inline Comments" of `smith-standards/SKILL.md` and shall give
no line range for it.

**GWT**:
- Given `smith-standards/references/HOOKS.md`
- When the `inline-comment-lint` entry is read
- Then it cites the "Inline Comments" rule of `smith-standards/SKILL.md` by
  name, and no `SKILL.md:` followed by a digit appears in the file
