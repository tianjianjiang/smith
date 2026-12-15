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
