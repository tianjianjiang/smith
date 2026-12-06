# smith-review wording — Intent

## Problem

Three sentences of `smith-review/SKILL.md` leave a reader free to reach a result the skill does not intend.

- The `/code-review` evidence rule (in the paragraph that starts "Mark `coderabbit` `ran`") names "test and fixture paths such as `*.test.*`". That is wider than the paths `/code-review` skips at low effort, so a diff made only of files under a `tests/` folder with no `.test.` in the name, such as `smith-review/scripts/tests/run-all.sh`, may be marked `NA:test-only` although the tool reviewed it.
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
