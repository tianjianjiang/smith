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
