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
- `sh smith-skills/scripts/tests/run-all.sh` prints `ALL PASS`.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
