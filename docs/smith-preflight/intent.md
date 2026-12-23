# Intent: skill scripts run from the skill's own folder

## Problem

Five skill lines and several commands in `smith-preflight`, `smith-checkpoint`
and `smith-szz` name a script of a skill through the skills folder of the
person's Claude Code profile. They work only while that folder is a link to the
checkout. A plugin that carries the skills makes the link redundant, and
removing it would stop `/smith-preflight`, `/smith-checkpoint` and the rework
census, and with them every ship. In pi the same lines work only because the
Claude Code link exists.

## Proposed outcome

- A skill names its own scripts by the folder that holds its `SKILL.md`, and
  a script of another skill by the sibling folder of that folder.
- The same text works in Claude Code with a link, with a plugin or with neither,
  and in pi.
- A script that needs a sibling skill finds it from its own location.
- A check fails when a skill or a script runs or reads a skill through a
  profile's skills folder.
- The live-state lines of `/smith-preflight` stay one plain call each.

## Affected users and systems

- Anyone who runs `/smith-preflight`, `/smith-checkpoint` or the rework census.
- `smith-preflight/SKILL.md` and `scripts/verify-spawn-ledger.sh`,
  `smith-checkpoint/SKILL.md`, `smith-szz/SKILL.md`, and the two manual
  examples in `smith-ctx-claude/REFERENCE.md` and
  `smith-ctx-claude/references/HOOKS.md`.
- The tests of the preflight probes.

## Constraints

- Claude Code replaces `${CLAUDE_SKILL_DIR}` in a skill's text, `!` lines
  included, by the folder of the skill
  (https://code.claude.com/docs/en/skills, "Available string substitutions":
  "Use this in bash injection commands"). pi does not; it tells the model where
  the skill lives and asks for paths relative to that folder
  (pi `docs/skills.md`). A live check of a scratch plugin confirmed that the
  substitution happens inside a `!` line and that
  `${CLAUDE_SKILL_DIR}/../«sibling»/scripts/«script»` runs.
- The evaluation runners link a scratch profile's skills to the checkout and
  fail a run whose command names the installed copy at `$HOME/.claude` or
  `$HOME/.smith`; a fixed path to the checkout would break them.
- The worktree-isolation guard could not verify a compound line with a default
  expansion, which is why the lines became one non-compound call
  (commit `d738a980`).

## Open questions

- None. The wording of the sentence added to each skill goes to the owner with
  the pull request.

## Out of scope

- Removing the links in any profile, and the plugin: another change.
- The harness running the `!` lines itself: in the runs checked, Claude Code
  asked the model to run them first, and in one of four runs the model declined.
  That is the same through a link and is not changed here.
