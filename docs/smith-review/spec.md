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
- When `git grep -n "tool names from it" -- smith-review/SKILL.md` runs
- Then it prints the one sentence, and `git grep -n "/code-review\|pr-review-toolkit\|coderabbit" -- smith-review/SKILL.md` prints nothing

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

## 2026-09-08: moved from `smith-review/references/spec.md`

### Spec: Multi-round code review effort level control
Status: approved. Based on: `smith-review/references/intent.md`

#### Requirements

##### Functional Requirements

**FR1**: `smith-review-claude/SKILL.md` MUST instruct using `/code-review low` in all convergence rounds
- Location: the paragraph "Effort level in iterative reviews" after Step 2
- Format: New sub-item "Effort level in iterative reviews"

**FR2**: `smith-review-claude/SKILL.md` MUST instruct including "use low effort level" in pr-review-toolkit spawn prompts
- Same location as FR1
- Explicit statement ensures consistent effort level across tools

**FR3**: `smith-review/SKILL.md` MUST instruct running exactly one instance of each review tool per round
- Location: Procedure § Full automated pass, after Step 2, in `smith-review/SKILL.md`
- Format: New sub-item "One instance per tool per round"

**FR4**: `smith-subagents/SKILL.md` MUST add "Multi-Round Review Discipline" section
- Location: After "Spawning: scope and tools", before "Contract template"
- Three rules: single instance, low effort, cost guard strategy

##### Non-Functional Requirements

**NFR1**: Preserve review signal quality
- Low effort must still catch high-confidence bugs
- Verification: existing convergence criteria unchanged

**NFR2**: Maintain tool coverage
- All applicable tools still run (no reduction in coverage)
- Change is effort level only, not tool selection

**NFR3**: Align with Claude Code parameters
- Use official effort level names: `low`, `medium`, `high`, `xhigh`, `max`, `ultra`
- Reference: https://code.claude.com/docs/en/code-review-local (retrieved 2026-11-10)

#### Design

##### File Modifications

**smith-review/SKILL.md**:
```markdown
2. **Full automated pass** — [existing text...]
   
   **Effort level in iterative reviews**: Use LOW effort for all convergence rounds:
   - `/code-review low` — quick check sufficient for iterative rounds
   - For `pr-review-toolkit:review-pr`, include "use low effort level" in the 
     subagent spawn prompt (explicit statement ensures consistency)
   - Rationale: shallow levels return fast, high-confidence findings; deep effort 
     reserved for single-pass pre-merge reviews
   
   **One instance per tool per round**: Run exactly ONE instance of each tool 
   per round, not multiple in parallel. Running multiple instances of the
   SAME tool is redundant and wastes tokens.
```

**smith-subagents/SKILL.md**:
```markdown
## Multi-Round Review Discipline

When spawning review tools in an iterative convergence loop (e.g., 
`@smith-review`, `/smith-ship`):

1. **One tool instance per round**: Spawn ONE instance of each designated 
   review tool (e.g., one `/code-review low`, one `pr-review-toolkit:review-pr`) 
   per round. The tools internally fan out their own subagents — multiple 
   instances of the same tool are redundant and waste tokens.

2. **Low effort level**: Use LOW effort for all rounds in convergence loops:
   - `/code-review low` — explicit flag
   - `pr-review-toolkit:review-pr` — include "use low effort level" in the 
     spawn prompt (explicit statement ensures consistency)
   - Rationale: shallow levels return fast, high-confidence findings sufficient 
     for iterative rounds; deep effort reserved for single-pass pre-merge reviews

3. **Cost guard per round**: The cost control is "bounded per round + verify 
   findings", not "fewer tools". Run all applicable tools, but run each ONCE 
   with LOW effort.
```

##### Design Decisions

**D1**: All rounds use low effort (not just subsequent rounds)
- Rationale: User confirmed strategy 2026-09-07
- Alternative considered: first round default, others low (rejected)

**D2**: Explicit prompt instruction for pr-review-toolkit
- Rationale: Explicit statement ensures consistent effort level across all review tools
- Approach: Include "use low effort level" in spawn prompt rather than relying on implicit behavior

**D3**: Add guidance to both smith-review and smith-subagents
- Rationale: smith-review is the orchestrator; smith-subagents is the spawning discipline
- Ensures consistency at both orchestration and execution levels

**D4**: Place new section in smith-subagents after "Spawning: scope and tools"
- Rationale: Extends spawning guidance with review-specific discipline
- Maintains logical flow: general spawning → review-specific → contract template

#### Dependencies

**External**:
- Claude Code bundled skill `/code-review`
  (https://code.claude.com/docs/en/code-review-local), v2.1.147 or later:
  section "2.1.147" of
  https://github.com/anthropics/claude-code/blob/main/CHANGELOG.md gives
  `/code-review` its effort levels
- Claude Code `pr-review-toolkit` plugin

**Internal**:
- `smith-review/SKILL.md` (modified)
- `smith-subagents/SKILL.md` (modified)
- `smith-ship/SKILL.md` (references smith-review, no changes)
- `smith-automation/SKILL.md` (references smith-review, no changes)

#### Acceptance Criteria

**AC1**: `grep -n "effort\|/code-review low" smith-review-claude/SKILL.md` returns new guidance
**AC2**: `grep -n "Multi-Round Review Discipline" smith-subagents/SKILL.md` returns new section
**AC3**: New text mentions both `/code-review low` AND pr-review-toolkit in `smith-review-claude/SKILL.md`
**AC4**: Existing convergence criteria in smith-review unchanged
**AC5**: No reduction in tool coverage (all applicable tools still required)

#### Evidence Base

- [Review locally with /code-review - Claude Code Docs](https://code.claude.com/docs/en/code-review-local) (retrieved 2026-11-10)
  - Documents effort levels `low` through `max`, plus `ultra`; `xhigh` per https://code.claude.com/docs/en/model-config#adjust-effort-level
  - "At `low`, the review reports the findings it's most confident in, so you see fewer false positives."

#### Impact

**Expected benefit**: Significant cost reduction in multi-round review loops (exact % unmeasured)
**Risk**: Low (shallow effort still catches high-confidence bugs per official docs)
**Affected users**: Engineers running `/smith-review` or `/smith-ship`

## 2026-12-20: correction of where the effort requirements are carried

FR1 and FR2 required `smith-review/SKILL.md` to name `/code-review low` and `pr-review-toolkit`, while `§receipt-names-harness-tools` (2026-12-18, above) requires that `git grep -n "/code-review\|pr-review-toolkit\|coderabbit" -- smith-review/SKILL.md` prints nothing. The newer requirement holds: FR1, FR2, AC1 and AC3 now name `smith-review-claude/SKILL.md`, where the paragraph "Effort level in iterative reviews" is; FR3 ("One instance per tool per round") names no tool and stays in `smith-review/SKILL.md`. The code block under "File Modifications" shows the text as first written, before the tool names moved.

FR3 names its own location, the paragraph after Step 2 of `smith-review/SKILL.md`, since FR1 no longer names that file.

## 2026-12-28: imagined findings are left for the user

An imagined finding is one that nobody met, nobody asked to have handled, and no existing test or build shows. The shared definition of done and the change's own criteria count as asked for. `§caused-finding` and `§review-parts-kept` now cover only findings that are not imagined. The comparisons with `origin/main` in `§unchanged-steps` and `§review-parts-kept` checked earlier changes only.

### §imagined-left

**EARS**: When a finding is imagined, `smith-review/SKILL.md` shall have it labelled only Imagined, recorded and left unchanged whatever its severity, and counted as closed, and the review shall go on.

**GWT**:
- Given a severe imagined finding and a finding that the change misses what the user asked for
- When the review goes on
- Then the second is fixed and the first is left unchanged

### §imagined-asked

**EARS**: When a review ends with an imagined finding recorded, `smith-review/SKILL.md` shall have the user asked which imagined findings to fix.

**GWT**:
- Given a review that recorded an imagined finding
- When the review reports at its end
- Then the user is asked which imagined findings to fix
