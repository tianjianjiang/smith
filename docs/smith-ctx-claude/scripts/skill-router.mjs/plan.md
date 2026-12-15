# Plan: skill-router reliance

## Files that change

- `AGENTS.md`: two passages ("Skill Loading", "Semantic Activation")
- `docs/smith-ctx-claude/scripts/skill-router.mjs/adr/`: one ADR
- `docs/smith-ctx-claude/scripts/skill-router.mjs/`: these documents

## Order of work

1. Documents, one commit.
2. Edit `AGENTS.md`.

## Risks

- `AGENTS.md` is always loaded; wording must stay short.
- `smith-ctx-claude/REFERENCE.md` still holds the trigger table; it is
  untouched and removal is the owner's call (see `intent.md`).

## Proof

- `git grep -n "safety net" AGENTS.md`: no output, exit 1 (SR-1).
- `git ls-files smith-ctx-claude/scripts/skill-router.mjs smith-ctx-claude/skill-triggers.json`:
  lists both files (SR-2).
- `bash tests/smith-ctx-claude/scripts/skill-router.sh`: last line
  `PASS: skill-router` (SR-2).

## Definition of done

Whatever `smith-dev`, `smith-preflight` and `smith-review` require of every
change of this repository.

## 2026-12-09: removal of the router

The first change's "Files that change", "Order of work" and "Proof" above
describe the earlier change; this section describes the removal.

### Files that change

- Removed by `git rm`: `smith-ctx-claude/scripts/skill-router.mjs`,
  `smith-ctx-claude/skill-triggers.json`,
  `tests/smith-ctx-claude/scripts/skill-router.sh`.
- `smith-ctx-claude/REFERENCE.md`: the section "Semantic Activation Trigger
  Table", the sentence that keeps the catalog in step with the table, and the
  word "router" in the description archive.
- `smith-ctx-claude/SKILL.md`: the pointer "moved trigger table".
- `smith-ctx-claude/references/HOOKS.md`: the overview row, the section
  "skill-router", the registration entry and the verification step, with the
  later steps renumbered.
- `AGENTS.md`: the router sentences of "Skill Loading" and "Semantic
  Activation", the pointer to the "Semantic Activation triggers below" and
  "alongside the router". No other text.
- `README.md`: the `skill-router` row of the hook table.
- `docs/skill-atomization/intent.md` and `plan.md`: the lines that tell a new
  skill to register in the table, and the risk that names the table as a safety
  net.
- `docs/smith-ctx-claude/scripts/skill-router.mjs/`: these documents and one ADR.
  They stay as history: the earlier decision is in force and this folder is the
  record of both.

### Order of work

1. Documents, one commit.
2. Check the seven rule notes of the table against the skills (below).
3. `git rm` the three files; edit the text above; run the tests.

### Risks

- The profiles still register the hook; until the owner removes the
  registration, each prompt runs a command that names a missing script. The
  merge waits for the owner's word that it is removed.
- A rule note of the table may carry a rule that no skill states. Checked
  against the skills; no sentence is added:

| Note of the table | Counterpart in a skill |
|---|---|
| "create the dedicated branch+worktree BEFORE the first edit" | `smith-dev/SKILL.md`: "Step 0 of every dev task — before the first edit: create a dedicated branch"; `smith-git/SKILL.md`: "Create a dedicated branch … before the first edit" |
| "retarget every child BEFORE merging or deleting its parent — gh pr merge --delete-branch CLOSES a still-pointing child" | `smith-gh-pr/SKILL.md`: "`gh pr merge --delete-branch` on a parent whose child still targets it CLOSES the child"; `smith-gh-pr/references/STACKS.md` |
| "a finding you will report is a claim -> try to disprove it, and carry a durable locator … for EVERY claim" | `smith-validation/SKILL.md`: "Name the disproof, then hunt it — for every finding you report", "Locator per claim", "No locator means the claim is labelled unsourced" |
| "a finding whose fix is mechanical MUST carry a committable fenced `suggestion` block" (twice) | `smith-gh-pr/references/REVIEW-WORKFLOW.md`: "A mechanical fix MUST carry a committable suggestion" |
| "report every check with PASS, FAIL, SKIP or N/A … a check missing from the line counts as a FAIL, and a SKIP authorizes nothing" | `smith-preflight/SKILL.md`: "A check missing from the line counts as a `FAIL`", "A `SKIP` authorizes nothing anywhere in this gate" |
| "a review that did not run looks identical to a clean one -> check status, not the finding count" | near: `smith-gh-pr/references/REVIEW-WORKFLOW.md`: "CodeRabbit fails OPEN — absence of review is NOT a pass" and "a failed lookup must never read as \"no findings\"" |

### Remaining hits

These merged documents of earlier changes name the router or the table and keep
their text:
`docs/.deprecated/plan.md`, `docs/.deprecated/spec.md`,
`docs/AGENTS.md/`, `docs/README.md/`, `docs/tools/eval/intent.md`,
`docs/smith-git/scripts/lib/hook-utils.mjs/spec.md`,
`docs/smith-removal/intent.md`, `docs/smith-removal/plan.md`,
`docs/smith-removal/spec.md`, `docs/smith-szz/intent.md`,
`docs/smith-szz/plan.md`,
`docs/smith-ctx-claude/scripts/tests/erasing-calls.test.sh/intent.md`,
`smith-checkpoint/references/checkpoint-state-integrity/plan.md`,
`smith-ctx-claude/references/instruction-enforcement/plan.md`,
`smith-gh-pr/references/intent.md`, `smith-gh-pr/references/spec.md`, and the
documents of this folder.

### Proof

1. `git ls-files smith-ctx-claude/scripts/skill-router.mjs smith-ctx-claude/skill-triggers.json tests/smith-ctx-claude/scripts/skill-router.sh`:
   no output (SR-3).
2. `git grep -l -i -E "skill-router|skill-triggers"`: lists only the files of
   "Remaining hits" (SR-4).
3. `git grep -n -i -E "Trigger Table|skill-router|skill-triggers" -- AGENTS.md smith-ctx-claude/REFERENCE.md docs/skill-atomization`:
   no output, exit 1 (SR-5).
4. `git grep -n -i "skill-router" -- smith-ctx-claude/references/HOOKS.md README.md`:
   no output, exit 1; the numbered steps of "Verification" in `HOOKS.md` run
   1 to 27 (SR-6).
5. `git ls-files smith-ctx-claude/scripts/skill-trigger-eval.mjs evals/smith-nuxt/SKILL.md/skill-trigger.json`
   lists them, and `sh tools/test/run.sh tests/smith-ctx-claude/scripts/skill-trigger-eval.sh`
   prints `PASS: skill-trigger-eval` and ends `ALL PASS` (SR-7).
6. `sh tools/test/run.sh --list | grep -c skill-router` prints 0, and
   `sh tools/test/run.sh --all` ends without a failure (SR-8).

### Definition of done

Whatever `smith-dev`, `smith-preflight` and `smith-review` require of every
change of this repository.
