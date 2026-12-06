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
- Keep blank lines between code blocks minimal

**Inline Comments**:
- Add no inline comments to code
- When code seems to need an inline comment, ask the user how to make the code self-explanatory instead
- Code must be self-documenting through clear naming, structure, and extraction of well-named functions
- Allowed exceptions (not inline comments): Config file value documentation (.env)

**File Format**:
- Have exactly one newline at the end of every file
- Use language-appropriate formatters before commits
- Use descriptive names following language conventions

## Acronym and Shorthand Expansion

These rules cover every output — anything you write that a human other than
you may read, for example chat, documents, commit and pull-request text,
code comments, diagrams including Mermaid node labels, logs, Slack messages,
and tickets. Assume every file you create or edit is an output; there is no
internal-file exemption.

- Expand every short form you introduced, on its first use in each output. A
  contraction made to fit a diagram node, a table cell, or a subject line is
  one you introduced: write `ground truth`, not `GT`.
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
- Replace internal index codes (`M1`, `S5`, `C-6`), names coined for this work
  whenever they were coined, and codes borrowed from another document's table
  with a descriptive name — quote the row's content, not its index code.
- Expand a standing term too when the output leaves this repository. A pull
  request, ticket, or Slack message reaches people who never load these
  instructions.
- State that an abbreviation's expansion is unknown rather than guessing one.
- Before calling any output done, scan it for short forms and codes, and
  check each against the rules above rather than from memory.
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
4. Shorthand you introduced expanded on first use
5. ISO 8601 timestamps with timezone
