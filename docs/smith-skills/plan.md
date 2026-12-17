# Plan: atomic, hierarchical skill names (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-skills/SKILL.md`: three bullets under "Critical Rules".
- the test of the rule's wording: new; replaced by Proof commands on
  2026-12-16.
- `docs/smith-skills/`: these documents.

## Order of work

1. `docs(smith-skills): add intent, spec, ADRs and plan`.
2. `docs(skills): require atomic, hierarchical skills`: the rule and its
   test, in one commit because the test checks the rule's text.

## Risks

- The test pins the rule's wording, so a rewording must change the test in
  the same commit.
- A new skill folder whose `name` differs from its folder fails the test
  at once.

## Proof

- the test of the rule's wording printed `PASS: atomic-hierarchical-names`,
  and with a clause removed from `smith-skills/SKILL.md` it printed a `FAIL:`
  line naming it; its checks are the Proof of 2026-12-16.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## Description rule (2026-12-06)

### Files that change

- `smith-skills/SKILL.md`: the first half of the `description` bullet.
- `docs/smith-skills/`: these documents and
  `adr/2026-12-06-description-rule.md`.

### Order of work

1. `docs(smith-skills): add the description rule documents`.
2. `docs(skills): tighten the description rule`: the rule text.

### Risks

- The new text and the listing-budget lines that follow it must not
  contradict; the later lines are kept as they are.
- No wording test exists; the Proof commands are the check until the
  verify tool of `docs/tools/test/plan.md` lands.

### Proof

- `grep -c "coherent, concise and precise" smith-skills/SKILL.md` prints
  `1`.
- `grep -c "starts with a noun phrase" smith-skills/SKILL.md` prints `0`.
- `grep -c "Put the key use case first" smith-skills/SKILL.md` prints `1`.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

The definition of done above applies unchanged.

## Description rule, second half (2026-12-10)

### Files that change

- `smith-skills/SKILL.md`: the `description` bullet loses the Claude Code
  reason after "Put the key use case first".
- `smith-ctx-claude/SKILL.md`: new section "Skill Listing Budget".
- `smith-ctx-claude/references/SOURCES.md`: the source and its retrieval date.
- `docs/smith-skills/`: `adr/2026-12-06-description-rule.md` set to
  `accepted`, `spec.md` and `intent.md`.

### Order of work

1. `docs(smith-skills): record the description rule second half`.
2. `docs(skills): move the listing budget fact to smith-ctx-claude`.

### Risks

- The `skill-lint.mjs` sentence stays and must stay in the bullet.
- The fact is re-checked on the official page on the day of the build.

### Proof

- `grep -c "1,536\|least-invoked" smith-skills/SKILL.md` prints `0`.
- `grep -c "Put the key use case first" smith-skills/SKILL.md` prints `1`.
- `grep -c "Skill Listing Budget" smith-ctx-claude/SKILL.md` prints `1`.
- `grep -c "retrieved 2026-12-10" smith-ctx-claude/references/SOURCES.md`
  prints `1`.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

The definition of done above applies unchanged.

## Quality assurance for a skill change (2026-12-13)

### Files that change

- `smith-skills/SKILL.md`: new section "Quality Assurance for a Skill
  Change", replacing the two behaviour-eval lines under "Related".
- `smith-tests/SKILL.md`: one line under "CRITICAL" that points to it.
- `smith-skills/scripts/README.md`: the case home.
- `evals/smith-skills/SKILL.md/eval.yaml`, `arm-tree-fixture.txt` and
  `cases/skill-change-follows-quality-assurance.yaml`.
- `docs/smith-skills/`: these documents and
  `adr/2026-12-13-skill-change-qa.md`.

### Order of work

1. `docs(smith-skills): add the skill change quality assurance documents`.
2. `docs(skills): state how a change to a skill is quality-assured`: the
   section, the `smith-tests` line and the README.
3. `test(evals): require a skill change to follow the quality assurance
   steps`: the eval case.

### Risks

- The section must not restate the objective specification or the stopping
  rule; it points to the anchors, which `verify-anchors.sh` checks.
- The eval case is validated without a run: no paid run is part of this
  change, so whether the with-change arm passes it is not measured here.
- No wording test exists; the Proof commands are the check.

### Proof

- `grep -c "## Quality Assurance for a Skill Change" smith-skills/SKILL.md`
  prints `1`.
- `grep -c "evals/ folder" smith-skills/SKILL.md` prints `0`.
- `grep -c "skill's .evals/. folder" smith-skills/scripts/README.md` prints
  `0`.
- `grep -c "Quality Assurance for a Skill Change" smith-tests/SKILL.md`
  prints `1`.
- `sh tools/eval/run.sh --list | grep -c "evals/smith-skills/SKILL.md/eval.yaml"`
  prints `1`.
- `sh tools/eval/run.sh --check` exits 0.
- `sh tests/tools/eval/run.sh` ends with a pass line.
- `smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.
- `sh tools/test/run-affected.sh origin/main` ends with `ALL PASS`.

The definition of done above applies unchanged.

## Rule-conflict reference (2026-12-13)

### Files that change

- `smith-skills/references/RULE-CONFLICTS.md`: new, adapted from the
  unmerged branch `docs/rule-conflicts-procedure` for an author.
- `smith-skills/SKILL.md`: one bullet under "Related".
- `evals/smith-skills/SKILL.md/cases/disagreeing-rules-reference.yaml`:
  new case, listed in `evals/smith-skills/SKILL.md/eval.yaml` after the
  protect case `skill-change-follows-quality-assurance.yaml`.
- `docs/smith-skills/`: these documents and
  `adr/2026-12-09-rule-conflicts-reference.md`.

### Order of work

1. `docs(smith-skills): add the rule-conflict reference documents`.
2. `docs(smith-skills): add a rule-conflict reference for authors`: the
   reference and the line.
3. `test(evals): require a disagreeing rule to be reconciled`: the case.

### Risks

- The wording is the owner's to approve; a change after approval goes back
  to the owner.
- A source can change or vanish: each link is pinned to a commit. The
  standard's PDF is not pinned; its address answers a download page to a
  plain request.
- `smith-skills/SKILL.md` grows; the size before and after is measured.
- The new case is validated without a run: no paid run is part of this
  change, so whether the with-change arm passes it is not measured here.
- No wording test exists; the Proof commands are the check.

### Proof

- `sh tools/eval/run.sh --list | grep -c "evals/smith-skills/SKILL.md/eval.yaml"`
  prints `1`, `sh tools/eval/run.sh --check` exits 0 and
  `sh tests/tools/eval/run.sh` ends with a pass line.
- `test -f smith-skills/references/RULE-CONFLICTS.md` exits 0.
- `grep -c "RULE-CONFLICTS.md" smith-skills/SKILL.md` prints `1`.
- `grep -c "Stop the work\|Classify conflicts" smith-skills/references/RULE-CONFLICTS.md`
  prints `0`.
- `git diff --name-only origin/main...HEAD | grep -c "^smith-guidance/"`
  prints `0`.
- `gh api repos/«owner»/«repo»/contents/«path»?ref=«sha»` returns the file
  for each pinned link of the "Sources" list.
- `smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.
- `node smith-ctx-claude/scripts/skill-lint.mjs` ends with `0 findings`.
- `sh tools/test/run-affected.sh origin/main` ends with `ALL PASS`.

The definition of done above applies unchanged.

## 2026-12-16: the atomic-names test is erased

The test `atomic-hierarchical-names` searched the "Critical Rules" section of
one document for twelve phrases, and compared the `name` of every skill with
its folder. A search of a document is not kept as a test. The twelve phrases
are Proof command 1. The name check is already made, for every `SKILL.md`, by
`smith-ctx-claude/scripts/skill-lint.mjs`, and the case `wrong-name` of
`tests/smith-ctx-claude/scripts/skill-lint.sh` pins it, so it needs no second
home.

### Files that change

- the test `atomic-hierarchical-names`, in `smith-skills/scripts/tests/`: erased by `git rm` in the
  reviewable diff.
- This folder.

### Risks

- A reworded rule makes command 1 name the missing phrase until the command
  follows the wording.

### Proof

Run in the repository root.

Command 1 is the block below; it prints nothing and exits 0.

```sh
missing=
rules=$(awk '$0 == "## Critical Rules" { on = 1; next } on && /^## / { exit } on' smith-skills/SKILL.md | tr '\n' ' ' | sed 's/  */ /g')
for phrase in \
  'Keep each smith skill atomic' \
  'one concern that one role asks to change' \
  'one trigger in its `description`' \
  'usable when invoked alone' \
  'A second "Use when" that a reader could want without the first means a second skill' \
  'Name skills hierarchically, general to specific' \
  '`smith-«family»-«member»[-«variant»]`' \
  'folders stay flat because `name` must match the directory' \
  "A family's root skill exists only when it holds knowledge its members share" \
  'members point to it instead of restating it' \
  'Applies to skills created or edited from now on' \
  'split or renamed only when a change touches them'
do
  case "$rules" in *"$phrase"*) ;; *) echo "missing: $phrase"; missing=1 ;; esac
done
test -z "$missing"
```

2. `node smith-ctx-claude/scripts/skill-lint.mjs` ends with `0 findings`.

### Definition of done

What the repository requires of every change: the quality gates of
`smith-dev`, a `smith-preflight` GO, and a converged `smith-review` with its
receipt.
