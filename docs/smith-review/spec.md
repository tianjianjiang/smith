# smith-review wording — Spec

> The why is in `intent.md`; the order of work is in `plan.md`; the decisions
> are in `adr/`. The authoritative text is `smith-review/SKILL.md`; the receipt
> format is `smith-review/scripts/review-receipt.mjs`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then. A
scenario is carried out by the command under "Proof" of `plan.md`, which reads
the lines of `smith-review/SKILL.md`.

## §test-only-paths

**EARS**: Where `/code-review` is marked `NA:test-only`, `smith-review/SKILL.md`
shall limit that mark to a diff whose every changed file is on a path or
matches a name pattern that the rule lists, and shall list them one by one.

**GWT**:
- Given the paragraph of `smith-review/SKILL.md` that defines the evidence for `/code-review`
- When a reader looks for the files that allow `NA:test-only`
- Then the paragraph names `test/`, `spec/`, `__tests__/`, `fixtures/`, `testdata/`, `*_test.*` and `*.test.*`, and no wider phrase such as "paths such as"

## §test-only-not-wider

**EARS**: If a changed file is `tests/smith-review/scripts/review-receipt.sh`, the rule
shall not allow `NA:test-only` for a diff that holds it alone.

**GWT**:
- Given a diff that changes only `tests/smith-review/scripts/review-receipt.sh`
- When the listed paths and patterns are matched against its path
- Then none matches, so `(none)` is evidence that `/code-review` ran

## §caused-finding

**EARS**: When a finding in code the branch does not change is caused by the
change, `smith-review/SKILL.md` shall treat it as a finding of the change, fixed
in the change when it is labelled Critical or Required.

**GWT**:
- Given a change that breaks a caller in a file the branch does not touch, and that finding verified and labelled Critical
- When the "Review scope" paragraph is applied
- Then the finding is fixed in the change, not reported as pre-existing

## §pre-existing

**EARS**: When a finding in code the branch does not change was not caused by
the change, `smith-review/SKILL.md` shall report it as pre-existing with a
follow-up citing its `path:line`.

**GWT**:
- Given a finding in an untouched file that the change did not cause
- When the "Review scope" paragraph is applied
- Then the finding is reported as pre-existing and a follow-up cites its `path:line`

## §unchanged-steps

**EARS**: The stop rule of step 5 and the fix rule of step 4 of
`smith-review/SKILL.md` shall stay as they are at `origin/main`.

**GWT**:
- Given step 5 and step 4 at `origin/main`
- When the change is compared with `origin/main`
- Then the lines of both steps are identical

## §review-pr-agents-named

**EARS**: Where the receipt line gives `pr-review-toolkit:review-pr` as run,
`smith-review/scripts/review-receipt.mjs write` shall require the form
`ran:«agent,…»` and shall refuse plain `ran` and an empty list.

**GWT**:
- Given a receipt line whose `pr-review-toolkit:review-pr` entry is `ran` or `ran:`
- When the line is written with `review-receipt.mjs write`
- Then the write is refused with "must name the agents that ran"

## §review-pr-agents-valid

**EARS**: If the agent list holds an unknown name, an empty name, a repeated
name, or lacks `code-reviewer`, then the validator shall refuse the line and
name the problem.

**GWT**:
- Given an agent list `code-reviewer,nonsense-agent`, `comment-analyzer`, `,code-reviewer` or `code-reviewer,code-reviewer`
- When the line is written
- Then the refusal names "unknown agent", "must include code-reviewer", "empty agent name" or "names an agent twice" respectively

## §review-pr-agents-accepted

**EARS**: Where the agent list names known toolkit agents including
`code-reviewer`, or the entry is `NA:«reason»`, the validator shall accept the
line, and `review-converged` shall pass over it.

**GWT**:
- Given a clean tree and a receipt line with `ran:code-reviewer,comment-analyzer`, or with `NA:unavailable`
- When the line is written and `smith-preflight/scripts/verify-review-receipt.sh` runs
- Then the receipt is written and the check prints `review-converged PASS`

## §other-tools-plain

**EARS**: If an entry other than `pr-review-toolkit:review-pr` carries an agent
list, then the validator shall refuse the line.

**GWT**:
- Given the line `/code-review ran:code-reviewer`
- When the line is written
- Then the refusal names "/code-review takes plain \"ran\""

## §stored-plain-ran

**EARS**: While a stored receipt holds plain `ran` for
`pr-review-toolkit:review-pr`, `review-converged` shall report the receipt as
incomplete.

**GWT**:
- Given a stored receipt for the current change whose review-pr entry is plain `ran`
- When `review-receipt.mjs check` runs
- Then it prints `review-converged FAIL:receipt incomplete`

## §skill-names-agents

**EARS**: `smith-review/SKILL.md` shall give the receipt entry as
`[ran:«agents»/NA]` and shall say that one agent is not the tool.

**GWT**:
- Given the "Plugin-pass receipt" paragraphs of `smith-review/SKILL.md`
- When a reader looks for how `pr-review-toolkit:review-pr` is marked
- Then the paragraph gives `ran:«agent,…»`, lists which agent each kind of change calls for, and says `code-simplifier` of the receipt is the separate plugin

## §points-to-objective

**EARS**: Step 0 and step 5 of `smith-review/SKILL.md` shall each cite the matching anchor of `smith-axiom-objective` as a pointer, and the file shall carry the pointer notice once above the first pointer.

**GWT**:
- Given `smith-review/SKILL.md`
- When `sh smith-axiom-identifier/scripts/verify-anchors.sh` runs
- Then it reports 0 problems, and `git grep -c "@smith-axiom-objective/SKILL.md#" -- smith-review/SKILL.md` prints 2

## §review-parts-kept

**EARS**: The skill shall keep the five severity labels and their behaviour, the labelling by the main thread, the receipt criterion, and who marks a finding closed.

**GWT**:
- Given `git diff origin/main -- smith-review/SKILL.md`
- When the removed lines are read
- Then the labels Critical, Required, Optional, Nit and FYI remain with their behaviour (the Required label now names the shared definition of done or the change's own criteria), and no sentence about the receipt criterion or who closes a finding is removed or reworded

## §required-defers-own-criteria

**EARS**: The Required label of `smith-review/SKILL.md` shall allow a deferral with a reason and the user's agreement for the change's own criteria only.

**GWT**:
- Given the Step 0 labels of `smith-review/SKILL.md`
- When `git grep -n "for its own criteria only" -- smith-review/SKILL.md` runs
- Then it prints the Required label

## 2026-12-18 — Generic receipt

The requirements `§test-only-paths` and `§test-only-not-wider` are withdrawn (ADR `docs/smith-review-claude/adr/2026-12-18-no-test-only-exemption.md`, `proposed`). `§review-pr-agents-named`, `§review-pr-agents-valid`, `§review-pr-agents-accepted`, `§other-tools-plain`, `§stored-plain-ran` and `§skill-names-agents` moved to `docs/smith-review-claude/spec.md`. The scenarios below are carried out by `tests/smith-review/scripts/review-receipt.sh`.

### §receipt-names-harness-tools

**EARS**: `smith-review/SKILL.md` shall require a receipt that names each review tool available in the harness and whether it ran, and shall say how a harness with and without a member `smith-review-«harness»` names its tools.

**GWT**:
- Given `smith-review/SKILL.md`
- When `git grep -n "takes its tool names from it" -- smith-review/SKILL.md` runs
- Then it prints the one sentence, and `git grep -n "code-review\|pr-review-toolkit\|coderabbit" -- smith-review/SKILL.md` prints nothing

### §script-names-no-tool

**EARS**: The generic receipt script shall name no tool of any harness.

**GWT**:
- Given `smith-review/scripts/review-receipt.mjs` and `smith-review/scripts/lib/review-receipt.mjs`
- When the test searches them for the tool names of `smith-review-claude/review-tools.json`
- Then none is found

### §unnamed-tools-pass

**EARS**: Where a line names no tool of a profile and no profile is active, the script shall accept it when every entry is `«tool» ran` or `«tool» NA:«reason»`, and refuse an empty line or an unreadable entry.

**GWT**:
- Given the line `alpha ran · beta NA:docs`, with `CLAUDECODE` unset
- When the line is written
- Then it is written and `check` prints `review-converged PASS`; `alpha`, `beta NA:` and an empty line are refused
