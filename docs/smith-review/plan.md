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

## Receipt names the review-pr agents (2026-12-07)

### Files that change

- `smith-review/scripts/lib/review-receipt.mjs`: the agent-list rule.
- `smith-review/scripts/tests/review-receipt.test.sh`: refusal and acceptance cases for `spec.md` `§review-pr-agents-named` to `§stored-plain-ran`.
- `smith-preflight/scripts/tests/verify-review-receipt.test.sh`: the fixture receipt takes the new form.
- `smith-review/SKILL.md`: the receipt paragraphs, step 2 and step 6 (`§skill-names-agents`).
- `docs/smith-review/`: these documents and the two ADRs of 2026-12-07.

### Order of work

1. `docs(smith-review): add intent, spec, plan and ADRs for the review-pr agents`.
2. `fix(review): name the review-pr agents in the review receipt`, the commit of #329 rebased on `origin/main`, with the fixture of the preflight test added.

### Risks

- A stored receipt with plain `ran` reads as incomplete; the branches reviewed before this lands need a new receipt.
- The list of toolkit agents in the validator drifts if the toolkit adds one; an unknown name is then refused until the list is edited.
- The form has no ruling behind it (ADR `proposed`).

### Proof

- `sh smith-review/scripts/tests/run-all.sh` ends with `ALL PASS`.
- `sh smith-preflight/scripts/tests/verify-review-receipt.test.sh` prints `PASS: verify-review-receipt`.
- Run against the validator of `origin/main`, the refusal cases of `smith-review/scripts/tests/review-receipt.test.sh` fail (it writes plain `ran`); on the branch they pass.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
