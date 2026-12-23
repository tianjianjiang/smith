# Spec: skill scripts run from the skill's own folder

> What is asked for, in `intent.md`; the decision, in `adr/`; the order of work,
> in `plan.md`. The tests are `tests/smith-skills/SKILL.md.sh`
> (`§no-profile-path`),
> `tests/smith-preflight/SKILL.md.sh` (`§one-plain-call`) and
> `tests/smith-preflight/scripts/verify-*.sh` (`§probe-from-skill-folder`,
> `§sibling-from-script`) and, for `§through-a-link`,
> `tests/smith-style/scripts/attribution.sh` and the two preflight tests of the
> spawn ledger and the review receipt.

## §no-profile-path

**EARS**: No tracked file outside `docs/`, `tests/`, `tools/`, `evals/` and
`.deprecated/` shall run or read a script or reference of a skill through a
profile's skills folder, whether by `.claude`, by the configuration-folder
variable or by a variable that holds that folder.

**GWT**:
- Given the tracked files outside those folders
- When they are searched for `…/.claude/skills/smith-«name»/scripts/`,
  `${CLAUDE_CONFIG_DIR:-…}/skills/smith-«name»/…` and `…}/skills"`
- Then nothing is found; at the commit before this change the search lists
  `smith-preflight`, `smith-checkpoint`, `smith-szz` and two manual examples.

## §one-plain-call

**EARS**: Each live-state `!` line of `smith-preflight/SKILL.md` shall be one
call of a script of the skill, `sh "${CLAUDE_SKILL_DIR}/scripts/«script».sh"
2>&1 || true`, with no default expansion, no second command and no
substitution.

**GWT**:
- Given the `!` lines that start with `sh ` in `smith-preflight/SKILL.md`
- When each is compared with that form
- Then each matches; a line with `${CLAUDE_CONFIG_DIR:-…}` or with `; …` fails.

## §probe-from-skill-folder

**EARS**: When `${CLAUDE_SKILL_DIR}` in a preflight line is replaced by the
folder of the skill, the line shall print the verdict its script prints, in a
folder that is no profile's skills folder.

**GWT**:
- Given a scratch folder that holds a copy of `smith-preflight` (and the
  skills its probes read) and no profile folder
- When the line is run with `${CLAUDE_SKILL_DIR}` replaced by the copy
  (`tools/test/helpers/skill-line.sh`)
- Then `verify-spawn-ledger`, `verify-review-receipt`, `verify-test-run` and
  `verify-default-branch-rules` print the verdicts of their cases, and a line
  with no `${CLAUDE_SKILL_DIR}` is refused.

## §sibling-from-script

**EARS**: `smith-preflight/scripts/verify-spawn-ledger.sh` shall find the guard's
report script in the sibling skill `smith-ctx-claude` from its own location, and
when that sibling is absent shall print `subagent-contract PROBE-UNAVAILABLE —
no guard is installed next to this skill`.

**GWT**:
- Given a folder with `smith-preflight` and `smith-ctx-claude`, and one with
  `smith-preflight` only
- When the line runs in each
- Then the first prints the ledger verdict and the second prints the
  unavailable text.

## §through-a-link

**EARS**: A script that a `SKILL.md` runs and that finds a file outside its own
skill from its own location shall resolve its own folder physically (`pwd -P`),
so that it prints the same when reached through a link to its skill folder as
when reached directly.

**GWT**:
- Given a scratch copy of the skills with a relative link `skills/«name»` to each
  skill folder
- When `smith-style/scripts/attribution.sh`, `verify-spawn-ledger.sh` and
  `verify-review-receipt.sh` run through those links
- Then each prints what it prints when run directly; before the fix the first
  printed nothing, the second `PROBE-UNAVAILABLE` and the third a module load
  error.
