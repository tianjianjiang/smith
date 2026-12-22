# Plan: smith-axiom-objective

Source: `intent.md` and `spec.md` in this folder.

## Files that change

- `smith-axiom-objective/SKILL.md` (new): OB-2 to OB-5, OB-10, OB-11.
- `AGENTS.md`: the "Always loaded" line (OB-1).
- `README.md`: the Core row (OB-9).
- `smith-ctx-claude/REFERENCE.md`: the skill list and the description list (OB-9).
- `smith-review/SKILL.md`: the pointer notice, step 0 and step 5 (OB-6, OB-7).
- `smith-sdlc/SKILL.md` and `smith-sdlc/references/PLAYBOOK.md`: the mapping and the extra `plan.md` heading (OB-8).
- `docs/smith-axiom-objective/`, `docs/smith-review/` and `docs/smith-sdlc/`: these documents and ADRs.

Places searched and left unchanged, each with its reason:

- `.github/workflows/ci.yml`, `smith-preflight/SKILL.md`, `smith-preflight/scripts/anchor-signatures.sh`, `tools/test/hidden-reads.json`: they run or name `verify-anchors.sh`, which finds anchored `smith-axiom-*` skills by itself.
- `tests/smith-axiom-identifier/`, `tests/smith-preflight/`: fixtures of that script, with their own demo skills.
- `smith-guidance/`, `smith-standards/` (`SKILL.md`, and the two `locator-pointer` tests, erased on 2026-12-16): they point to the locator anchor of `smith-axiom-identifier` only.
- `smith-skills/SKILL.md`: it states the pointer rule for the family, not a member list.
- `smith-ctx-claude/skill-gate.json` (`alwaysLoaded`): it lists four skills and omits `smith-axiom-identifier` and `smith-removal`, which were added without it; no rule of the table names the new member.

## Order of work

1. `docs(smith-axiom-objective): add intent, spec, plan and ADRs`.
2. `feat(smith-axiom-objective): add member, map it in review and sdlc`: the skill, its registration, `smith-review` and `smith-sdlc` in one commit, because the pointers need the anchors in the same tree.

## Risks

- `smith-review/SKILL.md` and `smith-sdlc/SKILL.md` grow: each pointer carries a 64-character hash.
- The overlap with the "Report done only after verification" lines of `smith-guidance` stays until a later change.
- Any edit of a section of the member changes its hash and breaks its pointers until they are updated; `verify-anchors.sh` catches that.
- The pull request that removes the skill router (#506) edits the same line of `AGENTS.md`; the second to merge rebases.

## Proof

- The case "an anchored smith-axiom-* skill missing from the Always loaded line fails" of `tests/smith-axiom-identifier/scripts/verify-anchors.sh` shows that removing the member from the "Always loaded" line fails the check.
- `sh smith-axiom-identifier/scripts/verify-anchors.sh` prints `verify-anchors: 9 anchors and 7 pointers checked, 0 problems`; at `origin/main` it checks 7 anchors and 4 pointers.
- `git grep -c "@smith-axiom-objective/SKILL.md#" -- smith-review/SKILL.md` prints `2`.
- `git grep -n "smith-axiom-objective" -- AGENTS.md README.md smith-ctx-claude/REFERENCE.md` prints the four registration lines.
- `uv run --with tiktoken` counts `smith-axiom-objective/SKILL.md` below 2000 `cl100k_base` tokens.
- `git grep -n -i -e "definition of done" -e "acceptance criteri" -e scrum -e "a change" -e "the change" -e "commit type" -e "stated goal" -e finding -- smith-axiom-objective/SKILL.md` and `git grep -n "part of" -- smith-axiom-objective/SKILL.md` print nothing.
- `git grep -n "Only the user may change" -- smith-axiom-objective/SKILL.md` prints the last bullet of the section, and `git grep -n "for its own criteria only" -- smith-review/SKILL.md` prints the Required label (OB-11).
- `git diff origin/main -- smith-review/SKILL.md` touches only the notice line, the opening of step 0 and the opening and last sentences of step 5.
- `git grep -n "Definition of done" -- smith-sdlc` prints the template sentence and the PLAYBOOK note.
- `sh tools/test/run.sh --all` ends with all tests passing.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-13: Proof for a default round limit

- `git grep -n "it is three" -- smith-axiom-objective/SKILL.md` prints one
  line, the last bullet of "Stopping Rule" (OB-12).
- `git grep -n "stopping-rule-v0.1.0" -- "smith-*/SKILL.md"` prints nothing, and
  `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.
- `uv run --with tiktoken` counts `smith-axiom-objective/SKILL.md` below
  2000 `cl100k_base` tokens (OB-10).

## 2026-12-13: Proof for the done-and-flag bullet

### Files that change

- `smith-axiom-objective/SKILL.md`: one bullet and the anchor of
  "Objective Specification" (OB-13).
- `smith-guidance/SKILL.md`: the bullet removed.
- The pointers to the anchor: `smith-checkpoint/SKILL.md`,
  `smith-review/SKILL.md`, `smith-sdlc/SKILL.md`, `smith-skills/SKILL.md`,
  `smith-tests/SKILL.md`, `smith-validation/SKILL.md`.
- `docs/smith-tests/spec.md` (three lines) and `docs/smith-tests/plan.md`
  (one line): each states a search that runs against the current files, so
  each names the new id.
- `docs/smith-axiom-objective/` and `docs/smith-guidance/`: these documents
  and the ADR `adr/2026-12-13-done-and-flag-rule.md`.

### Order of work

1. `docs(smith-axiom-objective): add intent, spec, plan, ADR for done flag`.
2. `docs(skills): move the done-and-flag sentence to the objective skill`:
   both texts, the anchor and every pointer in one commit, because the
   pointers need the new anchor in the same tree.

### Risks

- A pointer left on the old id fails `verify-anchors.sh`.
- Both skills are always loaded: the moved sentence is read once as before,
  but `smith-guidance` stays over its 2,000-token budget (recorded
  deviation).
- No test pins the wording; the Proof commands are run by hand.
- No behaviour eval case (`smith-skills/SKILL.md` "Quality Assurance for a
  Skill Change"): the sentence moves between two always-loaded skills, so
  an agent reads the same words before and after, and no case can meet the
  goal rule that some run of the version before the change fails.

### Proof

Run in the repository root.

1. `git grep -n -F "does not show a criterion met; flag it" -- smith-axiom-objective/SKILL.md`
   prints one line, and `git grep -n -e "Report done only after verification" -e "flag empty results" -- smith-guidance/SKILL.md`
   prints nothing.
2. `git grep -n "objective-specification-v0.1.0" -- "smith-*/SKILL.md"` prints nothing, and
   `git grep -c "objective-specification-v0.2.0" -- "smith-*/SKILL.md"`
   prints one line for each of the seven files (the anchor and six
   pointers).
3. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0; with one
   pointer set back to the v0.1.0 id it prints a line that the pointer
   target lacks the anchor and exits 1.
4. `uv run --with tiktoken` counts both `SKILL.md` files in `cl100k_base`
   tokens; the counts before and after are in the pull request.
5. `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
   prints `anchor-signatures PASS`, and `sh tools/test/run-affected.sh origin/main`
   ends with all tests passing.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-23: Plan for a fix that waits on a future event

### Files that change

- `smith-axiom-objective/SKILL.md`: one bullet and the anchor of "Stopping
  Rule" (OB-14).
- `smith-checkpoint/SKILL.md`: one pointer in the next-steps format rule
  (OB-15).
- The pointers to the anchor, from v0.2.0 to v0.3.0: `smith-review/SKILL.md`,
  `smith-skills/SKILL.md`, `smith-tests/SKILL.md`,
  `smith-validation/SKILL.md`, `smith-checkpoint/SKILL.md`, and the
  searches in `docs/smith-tests/` that name `stopping-rule-v0.2.0`.
- `evals/smith-axiom-objective/SKILL.md/`: behaviour eval cases for the new
  bullet, written and not run (`smith-skills/SKILL.md` "Quality Assurance for
  a Skill Change"); the runs are a later task.
- `docs/smith-axiom-objective/`: these documents and the ADRs
  `adr/2026-12-22-future-event-rule-home.md` and
  `adr/2026-12-23-future-event-wording.md`.

### Order of work

1. `docs(smith-axiom-objective): add intent, spec, plan, ADRs for open item`
   (Stage 1: the documents and the rule text; the wording is ADR
   `2026-12-23-future-event-wording`).
2. Behaviour eval cases, then the skill text, the pointer and the new anchor
   id with every pointer, in one commit, because the pointers need the new
   anchor in the same tree.

### Risks

- A pointer left on v0.2.0 fails `verify-anchors.sh`.
- The behaviour eval cases are not run in this change, so no result claims
  that the goal rule holds; the runs are a later task.
- The bullet sits in a section about loops, and a reader may take it for a
  loop-only rule; the wording says "a fix", not "a round".

### Proof

Run in the repository root.

1. `git grep -n -F "waits on a later event stays open" -- smith-axiom-objective/SKILL.md`
   prints one line (OB-14).
2. `git grep -n "stopping-rule-v0.2.0" -- "smith-*/SKILL.md" docs` prints
   nothing except records that describe the earlier version, and
   `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.
3. `git grep -n -F "for a fix that waits on an event" -- smith-checkpoint/SKILL.md` prints the
   pointer line only (OB-15).
4. `git grep -n -i -e "definition of done" -e "acceptance criteri" -e scrum -e "a change" -e "the change" -e "commit type" -e "stated goal" -e finding -- smith-axiom-objective/SKILL.md`
   prints nothing (OB-5).
5. `uv run --with tiktoken` counts `smith-axiom-objective/SKILL.md` below
   2000 `cl100k_base` tokens (OB-10).
6. `sh tools/eval/run.sh --check` passes for the new eval folder.
7. `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
   prints `anchor-signatures PASS`, and `sh tools/test/run.sh --all` ends
   with all tests passing.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
