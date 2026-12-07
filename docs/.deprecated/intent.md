# Retire smith-ctx-cursor and smith-ctx-kiro — Intent

## Problem

`smith-ctx-cursor` and `smith-ctx-kiro` still sit among the live skills at the
repository root, although smith no longer supports Cursor or Kiro. Both are
indexed in `AGENTS.md`, `README.md`, `smith-ctx/SKILL.md`,
`smith-ctx-claude/REFERENCE.md`, `smith-serena/SKILL.md` and
`smith-tools/SKILL.md`, and each has a skill-trigger eval file. A reader who
follows these pointers lands on a skill that is no longer maintained.

## Proposed outcome

- Both skills leave the live set, whole, and stay in the history and in a
  retirement folder, `.deprecated/`, at the repository root, which neither
  Claude Code nor pi loads.
- `.deprecated/README.md` has one row per retired skill, with the date, the
  reason and the replacement.
- No live text sends a reader to a retired skill.

## Affected users and systems

- Agents that load skills from the repository root: they stop seeing the two
  skills.
- Files that name the two skills, listed in `plan.md`.
- The skill-trigger eval files of the two skills, which move with them.

## Constraints

- A skill moves whole by `git mv`; no content is erased.
- Dated records stay as written: ADRs, merged documents under `docs/`, and the
  result files under `smith-ctx-claude/references/`.
- Each pointer text that is removed names only a retired skill; nothing else in
  the touched files changes.

## Open questions

- None.

## Out of scope

- `smith-ctx-claude-mode-auto`. It is also marked for retirement, but its
  pre-approval rules move into `smith-removal` and its model-safeguard fallback
  into `smith-ctx-claude`, and `smith-removal` does not exist at `origin/main`.
  It stays where it is.
- Threshold values in `smith-ctx/SKILL.md` and `AGENTS.md`, apart from deleting
  the Cursor and Kiro rows and lines that name the retired skills.
- The Kiro and Cursor lines of `AGENTS.md` that name no retired skill (the
  "Kiro Terminal" section and the compatibility list), and the IDE settings
  paths in `smith-tools/SKILL.md`.
- The skill count in the `README.md` heading "Skills (47 total)", which was
  already stale before this change.
- Prompts in the eval files of other skills that mention Cursor or Kiro.

# 2026-12-07: Retire smith-ctx-claude-mode-auto

## Problem

`smith-ctx-claude-mode-auto` is still a live skill. Its denial-handling rules
are general safety rules that the always-loaded `smith-guidance` and
`smith-removal` already state; its product facts (what auto mode is, which
actions it blocks, its fallback thresholds) belong to the official Claude Code
documentation and go stale in a copy. It also holds a recommendation of a
standing permission for a pull request merge, which the rule of
`smith-removal/SKILL.md` "Ask first" forbids. Ten live files point to it.

## Proposed outcome

- The skill moves whole to `.deprecated/smith-ctx-claude-mode-auto/`, as
  [2026-11-29-retired-skills-folder](adr/2026-11-29-retired-skills-folder.md)
  decides, and `.deprecated/README.md` gets its row.
- The pre-approval rules stay in `smith-removal/SKILL.md` (its "Ask first"
  section holds them since the rules-moved-in unit).
- The model-safeguard fallback section moves to `smith-ctx-claude`, with the
  corrections that the transcript notice is shown and that the field names are
  observed, not documented, and with the `/rewind` step.
- The `git branch -D` fact about a trashed worktree moves to `smith-worktree`.
- The rule that a boundary the user set is lifted only by the user's own
  message, found nowhere else, joins the sentence of `smith-guidance` that
  says silence or confidence is not a yes.
- `smith-ctx-claude/SKILL.md` holds one line with the URL of the official
  auto-mode documentation.
- No live text sends a reader to the retired skill.

## Affected users and systems

- Agents under Claude Code in auto mode: they find the official documentation
  instead of a copy.
- The files that name the skill, listed in `plan.md`.

## Constraints

- A skill moves whole by `git mv`; no content is erased.
- Dated records stay as written: ADRs, merged documents under `docs/`, and the
  result files under `smith-ctx-claude/references/`.
- `smith-ctx-claude/SKILL.md` stays within its budget.
- Rules carry no list of examples in parentheses and no wording that gives a
  program a human trait.

## Open questions

- The wording of the boundary clause in `smith-guidance/SKILL.md` and of the
  moved model-safeguard section is new text, made from the
  corrections that the record names; the owner may want it checked.
- The line about `git branch -D` of a branch whose worktree was trashed is the
  recorded fact in the words of `smith-worktree`.

## Out of scope

- The result files under `smith-ctx-claude/references/instruction-enforcement/`,
  which record past evaluations.
- The trigger router and its table beyond the two entries of the retired skill.
