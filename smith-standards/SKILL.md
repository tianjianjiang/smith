---
name: smith-standards
description: Universal coding standards. Always active. Use when writing code, logs, documentation, commit or pull-request text, or any other output.
---

# Universal Coding Standards

**Scope:** Universal coding standards (emoji, comments, acronyms, datetime)
**Prerequisites:** @smith-principles/SKILL.md

Pointers in this file need the smith-axiom skills; if one is not loaded, stop and ask the user.

## Universal Code Standards

- Keep code, logs, print statements, error messages, and documentation free
  of decorative emoji (x-mark, check mark, warning, memo, celebration,
  thumbs-up) — except user-facing UI text if explicitly requested.
  Functional Unicode symbols (→, ±×÷) are fine; checkmarks are redundant
  next to descriptive labels.

**Inline Comments**:
- Add no inline comments to code
- Each finished block of generated code, saved to a file or not, is checked for comments. A flagged block is regenerated without the comment, with the information it carried moved into names or extracted functions. When the block is still flagged after 2 regenerations, the reply shows the flagged comment and asks the user what to do with its information.
- Allowed exceptions (not inline comments): Config file value documentation (.env)

**File Format**:
- Have exactly one newline at the end of every file
- Use language-appropriate formatters before commits

## Messages

- Messages for a reader follow `@smith-illocution/SKILL.md`.

## Acronym and Shorthand Expansion

- Each short form is introduced in the same output at its first use: full
  wording first, the short form after it in parentheses.
- Outputs include drafts and diagrams inside a reply, planning files and
  every other file in the change.
- A term the field or the team already uses is used instead of a coined one.
- Leave the field's standing terms as they are — the vocabulary a reader of
  this repository already brings, such as `API`, `JSON`, `MCP`, `RAG`,
  `SQL`, and `URL`. Those are how the field writes; they are not
  compressions you made.
- Expand whatever you cannot place in either group — `LSP` reads as both
  Language Server Protocol and the Liskov Substitution Principle here.
- Let identifiers keep their own rules: branch names, the `type(scope):`
  prefix of commit and pull-request titles, filenames, code symbols, and
  literal code markers such as `TODO`. Identifiers follow
  `@smith-style/SKILL.md`, which owns the length threshold and the list of
  domain-standard terms. The description after the colon is prose.
- Name any referenced work in full on first use — book, paper, dataset, tool,
  experiment variant, internal document — with a one-line gloss and a
  locator, so a reader can follow the sentence without looking it up.
  Locator forms: `@smith-axiom-identifier/SKILL.md#locator-v0.1.0-sha256-5f2a4216646e1d9ba243e7540b8be7c5333685301a23944a74d52d1e22e1ee76`
- Expand a standing term too when the output leaves this repository. A pull
  request, ticket, or Slack message reaches people who never load these
  instructions.
- State that an abbreviation's expansion is unknown rather than guessing one.
- Before an output is shown, every short form and code in it is checked against the rules of this section.
- Add a glossary near the top of a long document as well as, never instead
  of, the inline expansion at each term's first appearance.

## DateTime Standards

**Timezone**: All timestamps MUST use local timezone dynamically
**Format**: ISO 8601 with timezone: `YYYY-MM-DDTHH:MM:SS±HH:MM`

**Examples:**
- Python: `datetime.now().astimezone().isoformat()` (automatically uses local timezone)
- JavaScript: `Temporal.Now.zonedDateTimeISO().toString({ smallestUnit: 'second', timeZoneName: 'never' })` where Temporal is available (`toISOString()` is UTC and does not meet this rule)

## Quality Standards

**Code Reuse**: ALWAYS check existing scripts before creating new ones; check `debug_scripts/` and language-specific tool directories

## Related

- @smith-principles/SKILL.md - Fundamental coding principles
- `@smith-style/SKILL.md` - Path and naming standards
- @smith-guidance/SKILL.md - AI agent behavior patterns (always active)
- `@smith-dev/SKILL.md` - Development workflow
- `@smith-tests/SKILL.md` - Testing standards
- `@smith-git/SKILL.md` - Version control
- `@smith-gh-pr/SKILL.md` - Pull request workflows
- `@smith-gh-cli/SKILL.md` - GitHub CLI operations

## Before You Finish

**Before committing or sending:**
1. No decorative emoji in code/logs
2. Exactly one trailing newline
3. Zero inline comments - code is self-explanatory
4. ISO 8601 timestamps with timezone
