---
name: smith-review
description: Multi-round local review loop. Use when the user runs /smith-review or asks to review local changes before a push.
argument-hint: [optional focus area]
allowed-tools: Bash(git *), Bash(gh *), Bash(node *review-receipt.mjs *)
---

# /smith-review — review the current change until convergence

Review-only (no commit/push/merge). For the full pipeline use `/smith-ship`.

Pointers in this file need the smith-axiom skills; if one is not loaded, stop and ask the user.

## Live state

- Branch diff stat against the default branch: !`git diff --merge-base origin/HEAD --stat 2>/dev/null || echo 'origin/HEAD unset'`
- Untracked files: !`git ls-files --others --exclude-standard :/`
- Branch: !`git branch --show-current`

## Procedure

**Review scope (every round).** Every review round reviews the branch
diff: everything the branch changes since it left its parent, uncommitted
changes and new files included, where the parent is the default branch
or, on a stacked branch, its parent branch. A finding in code the branch
diff changes, or in code it does not change but the change causes, labelled
Critical or Required (step 0), is fixed in the change unless step 5 closes
it otherwise; a finding in code it does not change that the change does not
cause is not fixed in the change: report it as pre-existing and record a
follow-up citing its `path:line` for its own change.

**Plugin-pass receipt (every round).** A round MUST end with a one-line receipt
naming each Claude Code review tool and whether it ran:
`coderabbit [ran/NA] · /code-review [ran/NA] · pr-review-toolkit:review-pr
[ran:«agents»/NA] · security-review [ran/NA] · code-simplifier [ran/NA]`.
`NA` needs a one-word reason (e.g. `NA:docs`). The change is NOT converged
until the receipt shows every applicable tool ran. Disclosing a skipped tool
is not a substitute for running it (`@smith-guidance` close-gaps). Resist the
bias to "use fewer tools".

Mark `coderabbit` `ran` only on the evidence `@smith-gh-pr` "CodeRabbit fails
OPEN" defines: a completed status over a non-empty file list. Every tool needs
its own completion evidence (`@smith-validation`: a missing signal is never a
passing one). For `/code-review`, `(none)` is that evidence unless every
changed file is one it skips at that effort level (at `low`, a path under
`test/`, `spec/`, `__tests__/`, `fixtures/` or `testdata/`, or a name matching
`*_test.*` or `*.test.*`): then mark it `NA:test-only`.

Mark `pr-review-toolkit:review-pr` by the agents that ran, never by the tool
name alone: `pr-review-toolkit:review-pr ran:code-reviewer,comment-analyzer,pr-test-analyzer`.
Every agent the diff calls for is listed (comment-analyzer for any text
change, pr-test-analyzer for any test change, silent-failure-hunter for error
handling, type-design-analyzer for new types, code-reviewer always), or the
line carries `NA:«reason»`. One agent is not the tool. The toolkit's own
code-simplifier agent, when it ran, is listed here; the receipt's
`code-simplifier` entry is the separate `code-simplifier:code-simplifier`
plugin.

Marshal ALL relevant review resources — both smith skills AND Claude Code
plugins/skills — not just one tool. Pick every one that applies to the change:
- smith: `@smith-gh-pr` (Code Review Cycle, Posting Review Findings), `@smith-validation`,
  `@smith-tests`, `@smith-subagents`, `@smith-skills`, `@smith-standards`,
  `@smith-style`, plus the language skills (`@smith-python`/`@smith-typescript`/
  `@smith-nuxt`/...) the diff touches.
- Claude Code bundled skill: `/code-review`.
- Claude Code plugins and subagents: `/review-pr` (pr-review-toolkit; its
  applicable agents), CodeRabbit, `code-simplifier:code-simplifier`, and relevant
  reviewer subagents.

0. **Define done first** — before round 1, state the change's own
   criteria (the checkable conditions that its commit type and stated goal
   require), which add to the shared definition of done, under the rule of
   `@smith-axiom-objective/SKILL.md#objective-specification-v0.1.0-sha256-66b765ecc034dbb805b0999635cf1ec904c98d41427ed9b590ce3ff0c2039d40`. Verify each finding, then label it yourself, never by a
   reviewer's own label (severity scale from
   https://github.com/addyosmani/agent-skills, `code-review-and-quality`):
   - **Critical**: a security issue, data loss, or something that worked
     before and the change breaks; fix it whatever the definition says
   - **Required**: the change misses the shared definition of done or its
     own criteria; fix it, or, for its own criteria only, defer it with a
     reason and the user's agreement
   - **Optional**, **Nit** or **FYI**: anything else; record it and change
     nothing

   Before applying any fix, check it against the change's stated goal: a
   fix that works around or contradicts the goal is the user's decision,
   so record the finding and ask instead of fixing, Critical included.
1. **Self-audit** against the applicable smith conventions first (cheap, no
   API call).
2. **Full automated pass** — run EVERY applicable tool above each round, not
   CodeRabbit alone; include `/review-pr` with every agent the diff calls for
   (the receipt rule above), a docs-only diff included. Use the tools that fit
   the change; do not skip available reviewers to save effort.
   
   **Effort level in iterative reviews**: Use LOW effort for all convergence rounds:
   - `/code-review low` — quick check sufficient for iterative rounds
   - For `pr-review-toolkit:review-pr`, include "use low effort level" in the 
     subagent spawn prompt for consistency
   - Rationale: shallow levels return fast, high-confidence findings; deep effort 
     reserved for single-pass pre-merge reviews
   - Before final merge: consider one HIGH/MAX effort pass for thorough verification
   
   **One instance per tool per round**: Run exactly ONE instance of each tool 
   per round, not multiple in parallel. Running multiple instances of the
   SAME tool is redundant and wastes tokens. This preserves tool coverage
   (step 2: "do not skip") while controlling cost through shallow effort
   depth, not fewer tools.
3. **Verify, don't rubber-stamp** — each finding is a claim; check it against
   the actual lines. For a bugfix, audit the execution path, not just style
   (`@smith-validation` Bugfix Discipline, Adversarial Verification).
4. **Fix & iterate** — apply fixes for verified findings labelled
   Critical or Required (step 0); re-review with the full set, each
   reviewer blind per the `@smith-subagents` evaluator rule.
   Cost guard is bounded PER ROUND + verify findings (not fewer tools). Drive
   iteration as a `/loop`/ralph loop that re-shares the relevant skills + diff
   each round (`@smith-ralph`, `@smith-automation`).
5. **Converge** — the review's test of the stopping rule
   (`@smith-axiom-objective/SKILL.md#stopping-rule-v0.1.0-sha256-79dd3d0b9a24d6657823815db522f0c8848e8c55c204585b0134d8067de809ee`) is canonical here
   (referenced from `@smith-gh-pr` and `@smith-ship`): stop once no
   Critical or Required finding is open AND the latest round's plugin-pass
   receipt shows no applicable tool skipped. Convergence is the
   main thread's call, never a reviewer's: each finding stays open until the
   main thread marks it, in that round's report, fixed (verified), needing no
   change, rejected with evidence, deferred with the user's agreement, or
   deferred under Review scope as pre-existing, with its follow-up's locator.
   A closed finding raised again without new evidence stays closed.
   Contradicting verdicts across
   rounds are settled on evidence; one the evidence cannot settle is a
   flip-flop, a terminal non-converged state of the rule: escalate the
   trade-off to the user and stop iterating. Report findings +
   verdict + the receipt in-band.
6. **Record the receipt** — on a converged verdict only, and once the
   reviewed change is committed exactly as reviewed (`/smith-ship` step 3,
   or the user), run `node «skills»/smith-review/scripts/review-receipt.mjs
   write "«plugin-pass receipt line»"` from the repository (add `--base
   «parent»` on a stacked branch). It refuses a dirty tree and a line that
   leaves a tool without `ran` or `NA:«reason»` or gives
   `pr-review-toolkit:review-pr` a missing or malformed agent list, and keys
   the receipt to the combined diff of HEAD against its merge base with the
   default branch, so a reword or a rebase that leaves that diff unchanged
   keeps it and any change to the diff needs a new review. `/smith-preflight`'s
   `review-converged` check reads it and gives `NO-GO` without it. Writing
   a receipt for a review that did not converge is a false report.

**Delivery when a PR exists.** Post findings to the PR one per turn, each
shown for an explicit yes before posting (`@smith-guidance`
External writes),
per `@smith-gh-pr`
"Posting Review Findings" (inline comments anchored to lines, a committable
`suggestion` block REQUIRED whenever the fix is mechanical, PR-level only for
cross-cutting findings). Without an open PR, report findings in-band.

Restate the outcome in your own message; do not point at tool output.
