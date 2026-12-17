# smith-review-claude — Spec

> The why is in `intent.md`; the order of work is in `plan.md`; the decisions
> are in `adr/`. The authoritative text is `smith-review-claude/SKILL.md`; the
> tool data is `smith-review-claude/review-tools.json`; the receipt script is
> `smith-review/scripts/review-receipt.mjs`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then. A
scenario is carried out by `tests/smith-review-claude/scripts/review-receipt.sh`
or by the command under "Proof" of `plan.md`.

The requirements `§review-pr-agents-named`, `§review-pr-agents-valid`,
`§review-pr-agents-accepted`, `§other-tools-plain`, `§stored-plain-ran` and
`§skill-names-agents` are those of `docs/smith-review/spec.md` of the same names,
moved here; their rule now sits in `review-tools.json`.

## §review-pr-agents-named

**EARS**: Where the receipt line gives `pr-review-toolkit:review-pr` as run, `review-receipt.mjs write` shall require `ran:«agent,…»` and refuse plain `ran` and an empty list.

**GWT**:
- Given a receipt line whose `pr-review-toolkit:review-pr` entry is `ran` or `ran:`
- When the line is written
- Then the write is refused with "must name the agents that ran"

## §review-pr-agents-valid

**EARS**: If the agent list holds an unknown, empty or repeated name, or lacks `code-reviewer`, then the script shall refuse the line and name the problem.

**GWT**:
- Given an agent list `code-reviewer,nonsense-agent`, `comment-analyzer`, `,code-reviewer` or `code-reviewer,code-reviewer`
- When the line is written
- Then the refusal names "unknown agent", "must include code-reviewer", "empty agent name" or "names an agent twice"

## §review-pr-agents-accepted

**EARS**: Where the agent list names known toolkit agents including `code-reviewer`, or the entry is `NA:«reason»`, the script shall accept the line and `review-converged` shall pass over it.

**GWT**:
- Given a clean tree and `ran:code-reviewer,comment-analyzer`, or `NA:unavailable`
- When the line is written and `smith-preflight/scripts/verify-review-receipt.sh` runs
- Then the receipt is written and the check prints `review-converged PASS`

## §other-tools-plain

**EARS**: If an entry other than `pr-review-toolkit:review-pr` carries an agent list, then the script shall refuse the line.

**GWT**:
- Given the line `/code-review ran:code-reviewer`
- When the line is written
- Then the refusal names "/code-review takes plain \"ran\""

## §stored-plain-ran

**EARS**: While a stored receipt holds plain `ran` for `pr-review-toolkit:review-pr`, `review-converged` shall report it as incomplete.

**GWT**:
- Given a stored receipt for the current change with plain `ran` for that entry
- When `review-receipt.mjs check` runs
- Then it prints `review-converged FAIL:receipt incomplete`

## §skill-names-agents

**EARS**: `smith-review-claude/SKILL.md` shall give the receipt entry as `[ran:«agents»/NA]` and say that one agent is not the tool.

**GWT**:
- Given `smith-review-claude/SKILL.md`
- When `git grep -n "One agent is not the tool" -- smith-review-claude/SKILL.md` runs
- Then it prints the line

## §tools-listed

**EARS**: The file `smith-review-claude/review-tools.json` shall list the five receipt tools, the tool that takes agents, its agents and the agent that always runs.

**GWT**:
- Given `smith-review-claude/review-tools.json`
- When the test reads it
- Then it lists `coderabbit`, `/code-review`, `pr-review-toolkit:review-pr`, `security-review` and `code-simplifier`, and `code-reviewer` is one of the agents

## §profile-whole

**EARS**: Where a line names a tool of a profile, the script shall refuse it unless it satisfies that whole profile.

**GWT**:
- Given the line `coderabbit ran · alpha ran`
- When the line is written
- Then the refusal names `/code-review has no "ran" or "NA:«reason»"`

## §active-in-claude-code

**EARS**: While the variable named by `activeWhenEnv` in `review-tools.json` is set, the script shall refuse a line that does not satisfy that profile, whatever tools it names.

**GWT**:
- Given the variable `CLAUDECODE` set and the line `alpha ran`
- When the line is written
- Then it is refused; with the variable unset the same line is written

## §history-valid

**EARS**: The receipts of merged pull requests shall validate with the variable set and unset.

**GWT**:
- Given the line `coderabbit ran · /code-review ran · pr-review-toolkit:review-pr ran:code-reviewer,comment-analyzer · security-review NA:docs · code-simplifier NA:docs`
- When it is written with the variable set and with it unset
- Then both writes succeed

## §code-review-evidence

**EARS**: `smith-review-claude/SKILL.md` shall give `(none)` as the completion evidence of `/code-review` and shall not allow `NA:test-only`.

**GWT**:
- Given `smith-review-claude/SKILL.md`
- When `git grep -n "test-only" -- smith-review-claude/SKILL.md smith-review/SKILL.md` runs
- Then it prints nothing

## §effort-low

**EARS**: `smith-review-claude/SKILL.md` shall instruct `/code-review low` in convergence rounds and "use low effort level" in the toolkit spawn prompt.

**GWT**:
- Given `smith-review-claude/SKILL.md`
- When `git grep -n "code-review low\|use low effort level" -- smith-review-claude/SKILL.md` runs
- Then it prints both lines

## §profile-unreadable

**EARS**: If a `smith-review-*/review-tools.json` does not parse, then the receipt script shall stop with one line that names the file and the first line of the error, and exit non-zero.

**GWT**:
- Given a `smith-review-broken/review-tools.json` holding `{"tools": [`
- When `review-receipt.mjs check` or `write` runs
- Then it prints one line `…/smith-review-broken/review-tools.json is unreadable: …` and exits non-zero; the test is `tests/smith-review/scripts/review-receipt.sh`

## Known limit

The variable is documented for the subprocesses that Claude Code spawns (https://code.claude.com/docs/en/env-vars, retrieved 2026-12-18). A receipt written from a shell that Claude Code did not spawn is held to the profile only by the tools it names.
