# smith-review wording — Intent

## Problem

Three sentences of `smith-review/SKILL.md` leave a reader free to reach a result the skill does not intend.

- The `/code-review` evidence rule (in the paragraph that starts "Mark `coderabbit` `ran`") names "test and fixture paths such as `*.test.*`". That is wider than the paths `/code-review` skips at low effort, so a diff made only of files under a `tests/` folder with no `.test.` in the name, such as `tests/smith-review/scripts/review-receipt.sh`, may be marked `NA:test-only` although the tool reviewed it.
- The "Review scope" paragraph says a finding in code the branch does not change is reported as pre-existing and not fixed. Step 0 says a Critical finding is fixed whatever the definition of done says. A Critical finding in unchanged code that the change itself causes (for example, a caller in an untouched file that the change breaks) falls under both, and the first reading defers it.
- Two further sentences were reported as conflicting with other records (the stop rule of step 5, the wording of step 4). Both reports are checked below.

## Proposed outcome

- The `NA:test-only` rule names the exact paths and name patterns it covers, so that no other diff is marked `NA:test-only`.
- A finding that the change causes is fixed in the change, whether it sits in changed or in unchanged code; only a finding the change did not cause is reported as pre-existing.

## Affected users and systems

- Anyone running `/smith-review` and `/smith-ship`, and the agents that read `smith-review/SKILL.md`.
- `smith-review/scripts/review-receipt.mjs` and `/smith-preflight` `review-converged` read the receipt line, whose format does not change.

## Constraints

- One sentence per rule; the wording follows what `/code-review` itself says it skips, not a wider guess.
- A wording rule is checked by reading the lines against their source, not by a sentence-pattern test.
- Only `smith-review/SKILL.md` and these documents change.

## Open questions

- Whether `/code-review` also skips files under `scripts/tests/` (a `tests/` folder). The list in the rule comes from the tool's own low-effort instruction as read when the rule was written; it names `test/`, not `tests/`. The behaviour of the external tool can be settled only by running `/code-review` on a diff that touches only such files, which a pi session cannot do.
- Whether a higher effort level shows the diff it read, and whether untracked files and stacked branches can pass the evidence rule with the default `/code-review` call. Settled only by running `/code-review` at a higher effort and reading its transcript.
- Whether a review needs a minimum number of rounds (for example three) before it counts as converged. Step 5 of `smith-review/SKILL.md` states no round count; see the ADR `2026-12-06-convergence-criteria`.

## Out of scope

- Stop on "a clean round or two Info-only rounds": already absent. `git grep -n -i "info-only\|clean round" -- smith-review smith-ship smith-gh-pr` at `origin/main` finds nothing; step 5 of `smith-review/SKILL.md` stops once no Critical or Required finding is open and the latest receipt shows no applicable tool skipped. No rewrite is built; the round-count question stays open above.
- Step 4 "apply high-confidence fixes": already absent. Step 4 of `smith-review/SKILL.md` reads "apply fixes for verified findings labelled Critical or Required (step 0)", and step 0 already sends a fix that contradicts the stated goal to the user. `git grep -n -i "tests come first" -- .` finds nothing in the repository, so no repository text conflicts with step 4; no exception for test edits is built.
- Whether `/code-review` skips `scripts/tests/` and whether a higher effort shows the diff it read: behaviour of an external tool, listed under Open questions, not built.
- A test that matches the wording of `SKILL.md` by pattern.

## 2026-12-07 — Receipt names the review-pr agents

### Problem

The plugin-pass receipt that `/smith-preflight` reads records `pr-review-toolkit:review-pr ran` as one word. The validator (`smith-review/scripts/lib/review-receipt.mjs`, entry pattern `^(\S+)\s+(ran|NA:\S.*)$`) accepts that line whatever was started. A receipt can therefore name the tool as run when only one of its agents ran, or when reviewers were started by hand and the tool was never used. The receipts of PRs #390 to #398 say `pr-review-toolkit:review-pr ran` although five reviewers were spawned by hand. The gap is present at `origin/main`: `smith-review/SKILL.md` gives the entry as `[ran/NA]`, and the test fixtures of `smith-review` and `smith-preflight` write the plain form.

### Proposed outcome

- The entry for `pr-review-toolkit:review-pr` names the agents that ran, for example `ran:code-reviewer,comment-analyzer`, or carries `NA:«reason»`; plain `ran` is refused.
- Every other tool keeps `ran` or `NA:«reason»`.
- The change continues the open pull request #329 and does not open a second one.

### Affected users and systems

- Anyone who writes a review receipt, and the agents that read `smith-review/SKILL.md`.
- `smith-review/scripts/review-receipt.mjs` (writes and checks) and `smith-preflight/scripts/verify-review-receipt.sh` (reads), whose fixture test also changes.
- A receipt already stored with plain `ran` reads as incomplete, so a branch reviewed before this lands needs its receipt recorded again before `/smith-preflight` gives GO.

### Constraints

- Least change: the form of #329, no new tool entry and no per-agent entries.
- Past receipts are not rewritten.
- Only `smith-review`, the fixture of the `smith-preflight` receipt test, and these documents change.

### Open questions

- The wording the already-merged receipts of PRs #390 to #398 should have used for five reviewers spawned by hand. The form above names toolkit agents only, so it has no entry for hand-started reviewers; the owner has not ruled on the wording. Those receipts stay as they are.
- Whether the form of #329 is the one the owner wants. No ruling names it; see the ADR `docs/smith-review-claude/adr/2026-12-07-review-pr-agents.md`, status `accepted`.

### Out of scope

- Rewriting the receipts of PRs #390 to #398.
- A tool listed twice in one receipt (the last entry wins) and the bare `catch` in `receiptState`: older than this change.
- Whether the other tool entries should name what ran: not asked.

## 2026-12-10 — Step 0 and step 5 point to the objective member

### Problem

Steps 0 and 5 of `smith-review/SKILL.md` hold, besides review-specific parts, two rules that are true of any process and any loop: when a process is done, and when a loop stops and what it does when it cannot. They sit in a skill that a pointer may not reach, so other skills cite them by step number.

### Proposed outcome

- Step 0 points to the "Objective Specification" anchor and step 5 to the "Stopping Rule" anchor of `smith-axiom-objective`.
- Step 0 states the change's own criteria as an addition to the shared definition of done, the Required label names both, and step 5 keeps Critical or Required as the review's test; every other review-specific sentence stays: the labels, the receipt criterion, who closes a finding, the settling of contradicting verdicts. See `docs/smith-axiom-objective/intent.md` and the ADR `2026-12-10-review-points-to-objective`, status `accepted`.

### Affected users and systems

Anyone who reads `smith-review/SKILL.md`; `smith-gh-pr` and `smith-ship`, which cite step 0 and step 5 and stay valid.

### Constraints

Step numbers do not change. Only `smith-review/SKILL.md` and these documents change.

### Open questions

None.

### Out of scope

Rewriting the step references in other skills.

### Required label and deferral (2026-12-11)

The Required label allows a deferral with the user's agreement only for the change's own criteria, never for the shared definition of done; the ADR is `docs/smith-axiom-objective/adr/2026-12-11-user-owns-criteria.md`.

## 2026-12-18 — Claude Code content moves to smith-review-claude

### Problem

`smith-review/SKILL.md` and its receipt script named Claude Code tools, agents and effort levels, which a skill for any harness may not.

### Proposed outcome

`smith-review` keeps the generic loop and a receipt that names each review tool of the harness; the Claude Code part is `smith-review-claude` (`docs/smith-review-claude/intent.md`). The ADRs `2026-12-06-caused-findings`, `2026-12-06-convergence-criteria` and `2026-12-06-fix-step-wording` are `accepted` and stay here; `2026-12-06-test-only-paths` (`superseded` by `2026-12-18-no-test-only-exemption`), `2026-12-07-review-pr-agents` and `2026-12-07-review-pr-docs-diffs` moved to `docs/smith-review-claude/adr/`.

### Affected users and systems

Anyone who reads `smith-review/SKILL.md` or runs its receipt script.

### Constraints

Receipts of merged pull requests keep validating; they are not rewritten.

### Open questions

The first two open questions of the first section are closed: the official pages list no paths that `/code-review` skips in a diff, and no rule depends on whether a higher effort level shows the diff it read. The minimum-round question stays open; the accepted ADR `2026-12-06-convergence-criteria` states no minimum.

### Out of scope

A member for another harness.

## 2026-09-08: moved from `smith-review/references/intent.md`

### Intent: Multi-round code review effort level control
Author: Mike Tian-Jian Jiang. Status: approved.

#### Problem
Multi-round convergence code reviews (`@smith-review`, `/smith-ship`) 
accumulate high costs because each round runs review tools 
(`/code-review`, `pr-review-toolkit:review-pr`) at default effort levels. 
The tools internally parallelize (4-6 subagents), but the smith skills 
lack explicit guidance on:
- Using LOW effort in iterative rounds
- Running ONE instance of each tool per round (not multiple in parallel)

This affects: development teams using smith skills for PR quality gates.

#### Proposed outcome
`smith-review/SKILL.md` and `smith-subagents/SKILL.md` explicitly instruct:
- Use `/code-review low` in all convergence rounds
- For `pr-review-toolkit:review-pr`, explicitly include "use low effort level" in spawn prompt (explicit statement ensures consistent effort level)
- Spawn exactly one instance of each review tool per round

Engineers see significant cost reduction in multi-round review loops while 
maintaining convergence quality.

#### Affected users and systems
**Files to modify:**
- `smith-review/SKILL.md` (Procedure § Full automated pass — add effort level guidance)
- `smith-subagents/SKILL.md` (new section: Multi-Round Review Discipline)

**Dependent workflows:**
- `smith-ship/SKILL.md` (orchestrates `/smith-review` loop)
- `smith-automation/SKILL.md` (references `/smith-review`)
- `smith-gh-pr/SKILL.md` (mentions review tools and convergence protocol)

**End users:**
- Engineers running `/smith-review` or `/smith-ship` with multiple iterations

#### Constraints
- Must preserve review signal quality (low effort still catches high-confidence bugs)
- Cannot reduce tool coverage (still run all applicable tools, just once each at low effort)
- Must align with Claude Code's `/code-review` effort levels (low/medium/high/xhigh/max/ultra per official docs; xhigh is model-dependent)
- All rounds use low effort (strategy confirmed 2026-09-07)

#### Open questions
None.

## 2026-12-28: imagined findings are left for the user

### Problem

A review can raise an imagined problem: one that nobody met, nobody asked to have handled, and no existing test or build shows. When such a finding is severe, the review fixes it before the user can decide whether it is worth the work.

### Proposed outcome

The review records an imagined finding, leaves it unchanged whatever its severity, and goes on. At its end, it asks the user which imagined findings to fix. The earlier statement that a finding the change causes is fixed in the change no longer covers imagined findings.

### Affected users and systems

Anyone who runs a review, and the skills that take the finding labels from the review loop.

### Constraints

All other findings are handled as before.

### Open questions

None.

### Success criteria

- A finding that the change misses what the user asked for is fixed.
- A severe imagined finding is left unchanged, and the user is asked about it at the end.
