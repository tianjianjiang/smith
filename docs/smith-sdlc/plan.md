# Plan: the intent.md no-technical-detail rule (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-sdlc/SKILL.md`: two sentences at the end of the first paragraph
  of Stage 1.
- `docs/smith-sdlc/`: these documents and
  `adr/2026-12-06-intent-no-detail.md`.

## Order of work

1. `docs(smith-sdlc): add intent, spec, ADR and plan for the intent rule`.
2. `docs(smith-sdlc): keep technical detail out of intent.md`: the rule.

## Risks

- The rule must not contradict the Stage 1 home sentence or the artifact
  chain; it adds to them and removes only the re-wrap of one line.
- A later reword of the rule must change `spec.md` in the same commit.

## Proof

- Joined lines, because the sentences are re-wrapped
  (§no-technical-detail, §where-detail-goes); prints `1`:

  ```sh
  tr '\n' ' ' < smith-sdlc/SKILL.md | grep -c 'it names no file, code, command or mechanism. Evidence goes to a regression test or an evaluation; design goes to `spec.md`.'
  ```

- `grep -n 'it names no$' smith-sdlc/SKILL.md` prints one line inside
  Stage 1 (`75:outcome and their limits ...`).
- `tr '\n' ' ' < smith-sdlc/SKILL.md | grep -o 'intent.md. states the problem.*design goes to .spec.md..' | grep -c '('`
  prints `0` (§rule-is-general).
- `git diff --numstat origin/main -- smith-sdlc/SKILL.md` prints `4`, `1`
  and the path (§rest-unchanged).
- `sh tools/test/run.sh --all` prints `ALL PASS`.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-10: the home of intent.md is the mirrored path

### Files that change

- `smith-sdlc/SKILL.md`: the last sentence of the first paragraph of
  Stage 1.
- `docs/smith-sdlc/`: these documents and
  `adr/2026-12-02-mirrored-home.md`.

### Order of work

1. `docs: add intent, spec, ADR and plan for the intent.md home`.
2. `fix(smith-sdlc): give intent.md the mirrored path as its home`.

### Risks

- A reader may take the sentence to move `spec.md` and `plan.md` too; the
  intent says it does not, and the repository already holds them in the
  same folder.
- The sentence gives no home to an intent that spans several repositories
  or whose subject has no path; this stays an open question of `intent.md`.

### Proof

- Joined lines, because the sentence is re-wrapped (§intent-home); prints
  `1`:

  ```sh
  tr '\n' ' ' < smith-sdlc/SKILL.md | grep -c -F "Home: \`docs/«mirrored path»/\`, the subject's repository path mirrored under \`docs/\`, which also holds the subject's \`spec.md\`, \`plan.md\` and \`adr/\`."
  ```

- `git grep -n -e 'intent/` folder' -e 'monorepo' -e 'intent repo' -- smith-sdlc/SKILL.md`
  prints nothing and exits 1 (§no-other-home).
- `sh tools/test/run.sh --all` prints `ALL PASS`.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-11: the general concepts of "done" map to the SDLC files

Part of `docs/smith-axiom-objective/plan.md`.

### Files that change

- `smith-sdlc/SKILL.md`: the pointer notice, the section "Objective Specification in the Chain", the Stage 3 sentence on the template headings.
- `smith-sdlc/references/PLAYBOOK.md`: the note after the `plan.md` template.
- `docs/smith-sdlc/`: this section and `adr/2026-12-11-objective-mapping.md`.

### Order of work

One commit with the member, since the pointer needs its anchor.

### Risks

- A reader may take "Definition of done" for a heading of the playbook; the PLAYBOOK note says it is smith's addition.

### Proof

- `sh smith-axiom-identifier/scripts/verify-anchors.sh` reports 0 problems.
- `git grep -n "Definition of done" -- smith-sdlc` prints two lines, the Stage 3 sentence and the PLAYBOOK note.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-16: each criterion stands on its own and cites an anchor where it must rely on another

### Files that change

- `smith-sdlc/SKILL.md`: one bullet in the section "Objective Specification in the Chain", after the bullet on a work item's own criteria.
- `evals/smith-sdlc/SKILL.md/`: `eval.yaml`, `arm-tree-fixture.txt` and two cases, a protect case and a goal case.
- `docs/smith-sdlc/`: this section and `adr/2026-12-16-independent-criteria.md`.

### Order of work

1. `docs(smith-sdlc)`: intent, spec, plan and ADR of this section.
2. `feat(smith-sdlc)`: the behaviour cases (written before the edit), then the bullet.

### Risks

- The bullet wording is approved text; any reword needs a new approval and the same change of `spec.md`.
- The behaviour cases are written and parse-checked but not run, because the runner needs a vendor key that this work does not use. The result of a run is open.

### Proof

- Joined lines, because the bullet is wrapped (§criteria-stand-alone); prints `1`:

  ```sh
  tr '\n' ' ' < smith-sdlc/SKILL.md | tr -s ' ' | grep -c -F -e "- Each success criterion of \`intent.md\` and each requirement of \`spec.md\` stands on its own: it restates a short condition rather than relying on its neighbours or on a position (\"below\", \"the same condition\"). Where it must rely on another item's definition, it cites that item's anchor as \`«path»#«anchor id»\`; the cited item has its own heading, and no two items cite each other. - The \`plan.md\` section \"Proof\""
  ```

- `git diff --numstat origin/main -- smith-sdlc/SKILL.md` prints `6`, `0` and the path (§bullet-placement).
- `sh smith-axiom-identifier/scripts/verify-anchors.sh` reports 0 problems.
- `node smith-ctx-claude/scripts/skill-lint.mjs smith-sdlc/SKILL.md` reports 0 findings.
- `sh tools/eval/run.sh --list` lists `evals/smith-sdlc/SKILL.md/eval.yaml` as a behaviour evaluation.
- Mutual citation, the ground of the last clause of the bullet: in a scratch git checkout, two tracked documents under `docs/` whose sections cite each other's anchors, with each anchor hash rewritten from the section's current text, make `sh smith-axiom-identifier/scripts/verify-anchors.sh «scratch»` exit 1 in each of five rounds, with the line `document reference docs/b.md lacks the anchor «id»`.
- `sh tools/test/run-affected.sh origin/main` passes.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
