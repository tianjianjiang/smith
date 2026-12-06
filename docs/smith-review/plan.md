# Plan: smith-review wording (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-review/SKILL.md`: the "Review scope" paragraph and the `/code-review` evidence sentence.
- `docs/smith-review/`: these documents and `adr/`.

## Order of work

1. `docs(smith-review): add intent, spec, plan and ADRs for the scope wording`.
2. `docs(review): list the NA:test-only paths, fix caused findings`.

## Risks

- The list of skipped paths comes from the low-effort instruction of `/code-review` as read when the rule was written; if the tool changes it, the list drifts. The Open questions of `intent.md` name what only a run of the tool can settle.
- The cause of a finding is a judgment; `§pre-existing` keeps the follow-up for what cannot be traced to the change.

## Proof

- `git grep -n "such as \`\*.test" -- smith-review/SKILL.md` prints nothing.
- `git grep -n "__tests__/" -- smith-review/SKILL.md` prints the one line of the evidence sentence, which also holds `test/`, `spec/`, `fixtures/`, `testdata/`, `*_test.*` and `*.test.*`.
- `git grep -n "the change causes" -- smith-review/SKILL.md` prints the "Review scope" lines.
- `git diff origin/main -- smith-review/SKILL.md` touches neither step 4 nor step 5.
- `sh smith-review/scripts/tests/run-all.sh` ends with all tests passing.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
