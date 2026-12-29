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

**Review receipt (every round).** A round MUST end with a one-line receipt
naming each review tool available in the harness and whether it ran:
`«tool» [ran/NA] · …`. A harness with a member `smith-review-«harness»` takes
its tool names from it; a harness without one names the tools it has.
`NA` needs a one-word reason (e.g. `NA:docs`). The change is NOT converged
until the receipt shows every applicable tool ran. Disclosing a skipped tool
is not a substitute for running it (`@smith-guidance` close-gaps). Resist the
bias to "use fewer tools".

Every tool needs its own completion evidence (`@smith-validation`: a missing
signal is never a passing one).

Marshal ALL relevant review resources — both smith skills AND the harness's
review tools — not just one tool. Pick every one that applies to the change:
- smith: `@smith-gh-pr` (Code Review Cycle, Posting Review Findings), `@smith-validation`,
  `@smith-tests`, `@smith-subagents`, `@smith-skills`, `@smith-standards`,
  `@smith-style`, plus the language skills (`@smith-python`/`@smith-typescript`/
  `@smith-nuxt`/...) the diff touches.

0. **Define done first** — before round 1, state the change's own
   criteria (the checkable conditions that its commit type and stated goal
   require), which add to the shared definition of done, under the rule of
   `@smith-axiom-objective/SKILL.md#objective-specification-v0.2.0-sha256-e4b3cd687912862424578d7c4c08d5fee67187a1f1bbfd223eab139554cf9aca`. Verify each finding, then label it yourself, never by a
   reviewer's own label (severity scale from
   https://github.com/addyosmani/agent-skills, `code-review-and-quality`):
   - **Imagined**, instead of any label below: nobody met it or asked for it,
     and no existing test or build shows it; record it and change nothing. The
     shared definition of done and the change's own criteria count as asked
     for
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
   one tool alone. Use the tools that fit the change; do not skip available
   reviewers to save effort.
   
   **One instance per tool per round**: Run exactly ONE instance of each tool 
   per round, not multiple in parallel. Running multiple instances of the
   SAME tool is redundant and wastes tokens. This preserves tool coverage
   (step 2: "do not skip") while controlling cost, not by fewer tools.
3. **Verify, don't rubber-stamp** — each finding is a claim; check it against
   the actual lines. For a bugfix, audit the execution path, not just style
   (`@smith-validation` Bugfix Discipline, Adversarial Verification).
4. **Fix & iterate** — apply fixes for verified findings labelled
   Critical or Required (step 0); re-review with the full set, each
   reviewer blind per the `@smith-subagents` evaluator rule.
   Cost guard is bounded PER ROUND + verify findings (not fewer tools). Each
   round re-shares the relevant skills and the diff.
5. **Converge** — the review's test of the stopping rule
   (`@smith-axiom-objective/SKILL.md#stopping-rule-v0.3.0-sha256-27f71975fd665a3e76227160550cc5e26fa693ce8832a93f1c78e220d9071fe7`) is canonical here
   (referenced from `@smith-gh-pr` and `@smith-ship`): stop once no
   Critical or Required finding is open AND the latest round's review
   receipt shows no applicable tool skipped. Convergence is the
   main thread's call, never a reviewer's: each finding stays open until the
   main thread marks it, in that round's report, fixed (verified), needing no
   change, rejected with evidence, imagined, deferred with the user's
   agreement, or
   deferred under Review scope as pre-existing, with its follow-up's locator.
   A closed finding raised again without new evidence stays closed.
   Contradicting verdicts across
   rounds are settled on evidence; one the evidence cannot settle is a
   flip-flop, a terminal non-converged state of the rule: escalate the
   trade-off to the user and stop iterating. Report findings +
   verdict + the receipt in-band, and ask which imagined findings to fix.
6. **Record the receipt** — on a converged verdict only, and once the
   reviewed change is committed exactly as reviewed (`/smith-ship` step 3,
   or the user), run `node «skills»/smith-review/scripts/review-receipt.mjs
   write "«receipt line»"` from the repository (add `--base
   «parent»` on a stacked branch). It refuses a dirty tree and a line that
   leaves a tool without `ran` or `NA:«reason»`, or breaks a rule its member
   gives, and keys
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
