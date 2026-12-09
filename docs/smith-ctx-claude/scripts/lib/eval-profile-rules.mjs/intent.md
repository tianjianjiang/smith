# Intent: the live evals read only commands that touch the installed copy

## Problem

The live evals of automatic context reset run Claude Code against a separate
evaluation profile, so that the user's own configuration stays untouched
(`smith-ctx-claude/references/auto-context-reset/spec.md`). The conditions
eval, `evals/smith-ctx-claude/scripts/enforce-clear.sh/auto-context-reset-conditions.live-eval.mjs`,
fails a run when a command of the transcript names the installed copy, the
user's own `~/.claude` or `~/.smith`. It asks `namesAnInstalledCopy` in
`smith-ctx-claude/scripts/lib/eval-profile-rules.mjs`.

That function ignores the default in `${CLAUDE_CONFIG_DIR:-$HOME/.claude}`
while the command leaves `CLAUDE_CONFIG_DIR` alone, because the variable then
points at the evaluation profile. It stops ignoring it as soon as the command
mentions `CLAUDE_CONFIG_DIR` anywhere, including as printed text. The command
`S="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/x"; ls "$S"; echo "CLAUDE_CONFIG_DIR=…"`
only reads the variable and prints its name, yet the function answers true.
Whether the model happens to print the name decides whether the eval fails,
so the eval fails at random.

A second, smaller defect sits in the cleanup of the context-reset live eval,
`evals/smith-ctx-claude/scripts/enforce-clear.sh/auto-context-reset.live-eval.mjs`. It removes
the empty `.serena` folders the run created with `rmdirSync` inside an empty
`catch {}`. A folder that is not empty is the expected refusal; any other
error (permission, a path that is not a folder) is swallowed and the leftover
goes unseen.

## Proposed outcome

- A command that only reads `CLAUDE_CONFIG_DIR`, or prints its name, does not
  count as naming the installed copy. A command that sets, unsets or drops the
  variable still does, as before.
- The cleanup ignores only the refusal for a folder that is not empty and
  reports every other error.

## Affected users and systems

Whoever runs the live evals of automatic context reset (they run only on
request, `SMITH_LIVE_CONTEXT_RESET_EVAL=1`), and the maintainers of
`smith-ctx-claude/scripts/lib/eval-profile-rules.mjs`.

## Constraints

- The existing cases of `tests/smith-ctx-claude/scripts/lib/eval-profile-rules.sh`
  keep their answers.
- Nothing the owner has not asked for is added: no new file, flag or setting.
- Files are moved aside, never erased.

## Open questions

- Draft rule: never run a live eval against the user's own configuration.
  It came out of the work on the live evals (the plan progress entry
  "Iteration 25" of that work) and is not adopted in any skill at
  `origin/main`. The owner has not ruled on it, so it is recorded here and not
  written into a skill. The code already refuses an evaluation profile that is
  the home folder or the default profile (`evalConfigFolderIsUsable`).
- The fix reads the arguments of `echo` and `printf` as printed text unless they
  run a command (`adr/2026-12-06-printed-text-ignored.md`). Whether a
  wider reading of quoted text is wanted is open.

## Out of scope

- Adopting the draft rule in a skill.
- The 24 eval-profile cases that already pass, and the other live evals.
