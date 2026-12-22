# README.md consistent with the repository — Spec (the contract)

> The why is in `intent.md`; the order of work and the Proof commands are in
> `plan.md`. The authorities are the skill folders of the repository root,
> `AGENTS.md` and `.deprecated/README.md`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## 2026-12-15: README.md revised whole

### §no-skill-count

**EARS**: `README.md` shall state no number of skills and no number of
supported tools.

**GWT**:
- Given `README.md`
- When Proof command 1 searches for a number before "skills", "total" or
  "tools"
- Then it prints nothing

### §catalog-matches-folders

**EARS**: The catalog table of `README.md` shall name every `smith-*` folder
of the repository root once, and no other `smith-*` name.

**GWT**:
- Given the repository root and `README.md`
- When Proof command 2 compares the folder list with the names in the table
- Then the two lists are identical

### §core-is-always-loaded

**EARS**: The "Core" row of the catalog shall name exactly the skills of the
"Always loaded" line of `AGENTS.md`.

**GWT**:
- Given `AGENTS.md` and `README.md`
- When Proof command 3 compares the two lists
- Then the two lists are identical

### §retired-apart

**EARS**: `README.md` shall name no skill of `.deprecated/` in the catalog
and shall say where retired skills are.

**GWT**:
- Given `.deprecated/` and `README.md`
- When Proof command 4 searches the catalog for each retired name and counts
  the mentions of `.deprecated/`
- Then it prints nothing for the names and `1` for the mentions

### §no-platform-list

**EARS**: `README.md` shall not hold the section "Platform Compatibility" or
a tool list by instruction-file format, and every reference number it cites
shall have exactly one entry in "References".

**GWT**:
- Given `README.md`
- When Proof commands 5 and 6 run
- Then the first prints nothing and the second prints nothing (the cited and
  the listed numbers are the same)

### §links-resolve

**EARS**: Every relative path that `README.md` names in backticks shall name
an existing file or folder of the repository; paths under `.git/` and
`.serena/` name local state of a checkout and are not checked.

**GWT**:
- Given `README.md` and the repository
- When Proof command 7 checks each path
- Then it prints nothing

### §hooks-router-row

**EARS**: The `skill-router` row of the hooks table shall be as at
`origin/main`.

**GWT**:
- Given the branch and `origin/main`
- When Proof command 8 diffs the README for that row
- Then it prints nothing

## 2026-12-22: README.md becomes a front page

> The test that carries out every scenario below is `tests/README.md.sh`; a
> label `§«id»` in it names the requirement. The authorities are the skill
> folders of the repository root, the `description` of each `SKILL.md`,
> `AGENTS.md`, `smith-ctx-claude/hooks.json` and the `HOOKS.md` references.
> Requirements of the section 2026-12-15 that name a different test still
> hold, except the two replaced here: §skill-tables replaces
> §catalog-matches-folders and §always-loaded-table replaces
> §core-is-always-loaded. The hook scripts are checked by
> `tests/smith-ctx-claude/hooks.json.sh`. §no-skill-count, §no-platform-list,
> §retired-apart and §links-resolve are carried out by the same test.

### §opening-quote

**EARS**: `README.md` shall open with the title, then the quotation "There's
no escaping reason, no denying purpose." and its attribution to Agent Smith,
*The Matrix Reloaded* (2003).

**GWT**:
- Given `README.md`
- When the test reads lines 1 to 5
- Then they are the title, the quotation and the attribution, word for word

### §description-opening

**EARS**: The paragraph under the quotation shall be one or two plain
sentences of at most 160 characters; it is also the description of the
GitHub repository.

**GWT**:
- Given `README.md`
- When the test reads the paragraph under the quotation
- Then it has at most two sentences and at most 160 characters, and is not a
  heading, a quotation, a code block or a table

### §commands-first

**EARS**: The first section of `README.md` shall be "Commands", and its table
shall list exactly the skills whose `SKILL.md` has a heading that starts with
`# /smith-`.

**GWT**:
- Given `README.md` and the skill folders
- When the test compares the commands of the table with those headings
- Then the two lists are equal, and the first `##` heading is "Commands"

### §quick-start

**EARS**: Where `README.md` gives a quick start, it shall give one subsection
per supported harness (Claude Code and pi), each with an install line and a
smoke test, and shall say that smith can be linked as the skills folder of
Claude Code.

**GWT**:
- Given `README.md`
- When the test reads the subsections "Claude Code" and "pi" of "Quick start"
- Then each holds a shell block and a "Smoke test", and the Claude Code part
  holds the line that links smith as the skills folder

### §lifecycle-text

**EARS**: The lifecycle diagram shall be text in a code block, followed by a
sentence that says in words what it shows.

**GWT**:
- Given `README.md`
- When the test reads the text before the first section
- Then a code block with the stages DEFINE to SHIP is followed by a
  paragraph that begins "The diagram in words:"

### §skill-tables

**EARS**: The tables of "Skills by stage" shall name every `smith-*` folder of
the repository root exactly once, with a link to its `SKILL.md`, and no
retired skill.

**GWT**:
- Given `README.md` and the skill folders, and copies with a folder listed
  twice, a link to another file and a retired skill named
- When the test compares the rows with the folders and `.deprecated/`
- Then every folder has one row whose link is its `SKILL.md`, no retired
  skill appears, and each copy fails

### §always-loaded-table

**EARS**: The first stage table, "Always loaded", shall name exactly the
skills of the "Always loaded" line of `AGENTS.md`.

**GWT**:
- Given `AGENTS.md` and `README.md`
- When the test compares the two lists
- Then they are equal

### §guard-limits

**EARS**: `README.md` shall state, for each guard it names, what it blocks and
what it does not block, and each named guard shall have a row in a `HOOKS.md`
reference of the skill that owns it.

**GWT**:
- Given the section "Guards" and the four `HOOKS.md` references
- When the test reads each row
- Then the table has the columns "Blocks" and "Does not block", each row has
  a non-empty "Does not block" cell, and its guard has a row in a reference

### §harness-limits

**EARS**: `README.md` shall hold a harness table with a "Limits" column and a
row for each supported harness, Claude Code and pi, and no other row.

**GWT**:
- Given `README.md`
- When the test reads the section "Harness support"
- Then the header has "Limits" and the first cells are "Claude Code" and "pi"

### §troubleshooting

**EARS**: `README.md` shall have a section "When something goes wrong".

**GWT**:
- Given `README.md`
- When the test searches the headings
- Then the section exists

### §outline-by-github

**EARS**: `README.md` shall hold no hand-written table of contents: no link to
an anchor of itself and no heading with "contents".

**GWT**:
- Given `README.md`, and a copy with a link to `#agent-smith`
- When the test checks each
- Then the first passes and the copy fails

### §headings-plain

**EARS**: No heading of `README.md` shall hold an emoji.

**GWT**:
- Given `README.md`, and a copy with an emoji in a heading
- When the test checks each
- Then the first passes and the copy fails

### §images-alt

**EARS**: Every image of `README.md` shall have a non-empty text alternative.

**GWT**:
- Given `README.md`, and a copy with `![](x.png)`
- When the test checks each
- Then the first passes and the copy fails

### §no-local-folders

**EARS**: `README.md` shall name no folder that a checkout keeps to itself:
none that `git check-ignore` reports, and none under `.git/`, `.serena/` or
`.trash/`.

**GWT**:
- Given the paths in backticks in `README.md`
- When the test asks git whether each is ignored
- Then none is, and none starts with a local folder

### §no-hook-table

**EARS**: `README.md` shall hold no hook table, and shall point to the
`HOOKS.md` references of the skills that own hooks.

**GWT**:
- Given `README.md`, and a copy with a hook table
- When `tests/README.md.sh` checks each
- Then the README has no row that names a script, and the copy fails

### §owner-rows

**EARS**: Every script that `smith-ctx-claude/hooks.json` registers shall have
a row in the overview table of the `references/HOOKS.md` of its owner, the
first folder of its path, and every script named in the overview table of the
`HOOKS.md` of `smith-ctx-claude`, `smith-git`, `smith-standards` or
`smith-serena` shall be registered under that owner.

**GWT**:
- Given `hooks.json` and the four references
- When `tests/smith-ctx-claude/hooks.json.sh` compares them both ways, with a
  copy of `hooks.json` that registers a script without a row and a copy that
  lacks the handler of a row
- Then the real files agree, and each copy fails and names its script

### §no-reader-kind

**EARS**: `README.md` shall not say whether its reader is a person or a
program.

**GWT**:
- Given `README.md`
- When the test searches for "human" and "machine"
- Then it finds neither
