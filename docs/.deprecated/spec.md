# Retire smith-ctx-cursor and smith-ctx-kiro — Spec (the contract)

> The why is in `intent.md`; the order of work and the Proof commands are in
> `plan.md`. Decisions: `adr/`. Each scenario names the Proof command of
> `plan.md` that carries it out.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §moved-whole

**EARS**: The repository shall hold `smith-ctx-cursor` and `smith-ctx-kiro` only
as `.deprecated/smith-ctx-cursor/SKILL.md` and
`.deprecated/smith-ctx-kiro/SKILL.md`, moved by `git mv` with their content
unchanged, and shall hold no such folder at the repository root.

**GWT**:
- Given the branch after the change
- When Proof command 1 lists the root folders and the moved files
- Then no root folder has either name, both `SKILL.md` files are under
  `.deprecated/`, and `git diff -M --stat origin/main` shows them as renames

## §readme-rows

**EARS**: `.deprecated/README.md` shall hold one table row per retired skill,
with its name, date, reason and replacement, and exactly two rows.

**GWT**:
- Given `.deprecated/README.md`
- When Proof command 2 counts the rows that name a retired skill
- Then it prints 2

## §no-live-pointer

**EARS**: No live file shall name `smith-ctx-cursor` or `smith-ctx-kiro`; the
files under `docs/` dated before the change, the ADRs, the result files under
`smith-ctx-claude/references/` and `.deprecated/` are not live.

**GWT**:
- Given the branch after the change
- When Proof command 3 searches the tracked files outside those paths
- Then it prints nothing

## §platform-reference

**EARS**: "Platform Reference" of `smith-ctx/SKILL.md` shall list the Claude
Code row only, and the platform detection of `AGENTS.md` shall list no Cursor
or Kiro step.

**GWT**:
- Given the two files
- When Proof command 4 searches them for the removed rows and steps
- Then it prints nothing, and the Claude Code row is still present

## §eval-files

**EARS**: `smith-ctx-claude/evals/skill-trigger/` shall hold no file for the two
retired skills, and `.deprecated/«name»/skill-trigger.json` shall hold each one,
unchanged.

**GWT**:
- Given the branch after the change
- When Proof command 5 lists both places
- Then the two files are under `.deprecated/` and not under `evals/`

## §tests-pass

**EARS**: The test runners of the touched files shall pass.

**GWT**:
- Given the branch after the change
- When Proof command 6 runs them
- Then each exits 0

# 2026-12-07: Retire smith-ctx-claude-mode-auto

## §mode-auto-moved

**EARS**: The repository shall hold `smith-ctx-claude-mode-auto` only as
`.deprecated/smith-ctx-claude-mode-auto/SKILL.md`, moved by `git mv`, with its
skill-trigger eval file at `.deprecated/smith-ctx-claude-mode-auto/skill-trigger.json`,
and `.deprecated/README.md` shall hold one row for it.

**GWT**:
- Given the branch after the change
- When Proof command 7 lists the root folder, the moved files and the table row
- Then no root folder has the name, both files are under `.deprecated/`, and the
  table has the row

## §mode-auto-no-live-pointer

**EARS**: No live file shall name `smith-ctx-claude-mode-auto`; the ADRs,
`docs/`, the result files under `smith-ctx-claude/references/instruction-enforcement/`
and `.deprecated/` are not live.

**GWT**:
- Given the branch after the change
- When Proof command 8 searches the tracked files outside those paths
- Then it prints nothing

## §mode-auto-kept

**EARS**: `smith-ctx-claude/SKILL.md` shall hold one line with the URL of the
official auto-mode documentation; `smith-ctx-claude/REFERENCE.md` shall hold the
model-safeguard fallback section; `smith-worktree/SKILL.md` shall state that git
refuses `git branch -D` of a branch still checked out in a trashed worktree
until `git worktree prune` runs.

**GWT**:
- Given the three files
- When Proof command 9 searches them
- Then each statement is found once

## §mode-auto-boundary

**EARS**: `smith-guidance/SKILL.md` shall state that a boundary the user set is
lifted only by the user's own message, not by a judgment that its condition is
met, in the sentence that says silence or confidence is not a yes.

**GWT**:
- Given `smith-guidance/SKILL.md`
- When Proof command 12 searches it for the clause
- Then the clause is found once, in the same bullet as "is not a yes"

## §mode-auto-router

**EARS**: `smith-ctx-claude/skill-triggers.json` shall hold no entry for the
retired skill, and the trigger-router test shall expect no suggestion of it.

**GWT**:
- Given the branch after the change
- When Proof command 10 runs the router test
- Then it passes and the trigger file names no retired skill

# 2026-12-08: Retire smith-ralph

## §ralph-moved

**EARS**: The repository shall hold `smith-ralph` only as
`.deprecated/smith-ralph/` (its `SKILL.md`, `agents/`, `references/`), moved
by `git mv`, with its skill-trigger eval file at
`.deprecated/smith-ralph/skill-trigger.json`, and `.deprecated/README.md`
shall hold one row for it.

**GWT**:
- Given the branch after the change
- When Proof command 13 lists the root folder, the moved files and the table
  row
- Then no root folder has the name, the files are under `.deprecated/`, no
  tracked file is under `evals/smith-ralph`, and the table has the row

## §ralph-no-live-mention

**EARS**: No tracked file shall name Ralph, case-insensitive, except the
files under `docs/`, `.deprecated/` and
`smith-ctx-claude/references/instruction-enforcement/`.

**GWT**:
- Given the branch after the change
- When Proof command 14 searches the tracked files outside those paths
- Then it prints nothing

## §ralph-rules-kept

**EARS**: Where a sentence named Ralph and its rule holds without it, the
rewritten sentence shall keep the rule and shall hold no word of Ralph; the
sentences are those the pull request body lists, each beside its old text.

**GWT**:
- Given the files that held such a sentence
- When Proof command 15 searches the files that held such a sentence
- Then it prints nothing about Ralph, and the layer-3 diff shows each
  rewritten sentence beside its old text

## §ralph-hooks

**EARS**: `smith-ctx-claude/scripts/lib-plan.sh` shall define no constant or
helper about Ralph, and the context hook scripts shall hold no comment about
it; the three hooks shall behave for a session without a Ralph state file as
they did.

**GWT**:
- Given a session whose directory has no Ralph state file
- When Proof command 16 runs the plan-injection test, whose cases for
  `inject-plan.sh`, `enforce-clear.sh` and `on-session-clear.sh` do not
  mention Ralph
- Then every case passes, the results line is `211/211 passed`, and the
  output holds no `SKIP Tests 23-31` line

## §ralph-tests-gone

**EARS**: `tests/smith-ctx-claude/scripts/inject-plan.sh` shall hold no case,
helper, guard or `SKIP` line about Ralph.

**GWT**:
- Given the test file after the change
- When Proof command 17 searches it
- Then it prints nothing
