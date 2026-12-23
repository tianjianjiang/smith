# Plan: skill scripts run from the skill's own folder

> What is asked for, in `intent.md`; what must hold, in `spec.md`; the
> decision, in `adr/`.

## Files that change

- `smith-preflight/SKILL.md`: five `!` lines use `${CLAUDE_SKILL_DIR}`; one
  sentence says what it is.
- `smith-preflight/scripts/verify-spawn-ledger.sh`: finds the sibling skill from
  its own folder; the unavailable text changes.
- `smith-checkpoint/SKILL.md`: six commands use `${CLAUDE_SKILL_DIR}` (two of
  them `${CLAUDE_SKILL_DIR}/../smith-ctx-claude/…`); one sentence.
- `smith-szz/SKILL.md`: the census command; one sentence.
- `smith-ctx-claude/references/HOOKS.md` (a check typed in a terminal) and
  `smith-ctx-claude/REFERENCE.md` (a manual registration example): the path of
  the checkout, `$HOME/.smith`.
- `smith-preflight/scripts/verify-review-receipt.sh`, `verify-spawn-ledger.sh` and
  `smith-style/scripts/attribution.sh`: the script's own folder is resolved with
  `pwd -P`.
- `tools/test/helpers/skill-line.sh` and `skill-links.sh` (new), the four
  `tests/smith-preflight/scripts/verify-*.sh`, and
  `tests/smith-skills/SKILL.md.sh` and `tests/smith-preflight/SKILL.md.sh` (new).
- `docs/smith-preflight/`: these documents.

The docs of this change sit under `docs/smith-preflight/` because that skill
holds most of the lines; the other skills are named in each section.

## Order of work

1. Commit these documents.
2. Write the tests: `tests/smith-skills/SKILL.md.sh` fails on the commit before; the four
   probe tests fail because the lines do not use `${CLAUDE_SKILL_DIR}`.
3. Change the files until they pass.
4. Run `sh tools/test/run.sh --all`: two checkpoint commands call another skill.
5. Ship with `/smith-ship`.

## Risks

- `${CLAUDE_SKILL_DIR}` stays literal in pi; the added sentence tells the agent
  to use the folder of the `SKILL.md`. The sentences are skill text and go to
  the owner with the pull request.
- In the runs checked, Claude Code asked the model to run the `!` lines
  instead of running them, and the model declined once in four runs. The same
  holds through a link; not changed here.
- A skill folder may be reached through a link, so a script that finds a file
  outside its own skill resolves its own folder physically; the other scripts
  that a `SKILL.md` runs were run directly and through such links and print the
  same.
- A manual example that names `$HOME/.smith` fixes the checkout location for
  that example only.

## Proof

- `sh tests/smith-skills/SKILL.md.sh` prints
  `PASS: skill-script-paths`; on the commit before the change it lists the
  lines named in `spec.md` and exits 1.
- The four `tests/smith-preflight/scripts/verify-*.sh` print `PASS`.
- Each `!` line of `smith-preflight/SKILL.md` is one plain call
  (`§one-plain-call`, `sh tests/smith-preflight/SKILL.md.sh`), as before the change, so the worktree-isolation guard
  sees what it saw.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

## Definition of done

What the repository requires of every change:

- Formatters, linters and tests pass (`smith-dev/SKILL.md`, "Code Quality").
- `/smith-preflight` gives GO (`smith-preflight/SKILL.md`).
- `/smith-review` reports converged and its receipt is recorded
  (`smith-review/SKILL.md`, steps 5 and 6).
- Commit messages, branch name and pull request body follow
  `smith-style/SKILL.md` and `smith-gh-pr/SKILL.md`.
- This plan matches what was built.
