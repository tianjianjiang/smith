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
- `sh tools/test/run.sh --all` ends with all tests passing.

## Receipt names the review-pr agents (2026-12-07)

### Files that change

- `smith-review/scripts/lib/review-receipt.mjs`: the agent-list rule.
- `tests/smith-review/scripts/review-receipt.sh`: refusal and acceptance cases for `spec.md` `§review-pr-agents-named` to `§stored-plain-ran`.
- `tests/smith-preflight/scripts/verify-review-receipt.sh`: the fixture receipt takes the new form.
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

- `sh tools/test/run.sh --all` ends with `ALL PASS`.
- `sh tests/smith-preflight/scripts/verify-review-receipt.sh` prints `PASS: verify-review-receipt`.
- Run against the validator of `origin/main`, the refusal cases of `tests/smith-review/scripts/review-receipt.sh` fail (it writes plain `ran`); on the branch they pass.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## Step 0 and step 5 point to the objective member (2026-12-10)

Part of `docs/smith-axiom-objective/plan.md`.

### Files that change

- `smith-review/SKILL.md`: the pointer notice, the opening of step 0, the opening and last sentences of step 5 (`§points-to-objective`, `§review-parts-kept`).
- `docs/smith-review/`: this section and the ADR `2026-12-10-review-points-to-objective`.

### Order of work

The Required label also reads "for its own criteria only, defer it ..." (`§required-defers-own-criteria`), added in a later commit.

One commit with the member (`docs/smith-axiom-objective/plan.md`), since the pointers need its anchors.

### Risks

The file grows by the length of two hashes.

### Proof

- `sh smith-axiom-identifier/scripts/verify-anchors.sh` reports 0 problems.
- `git grep -c "@smith-axiom-objective/SKILL.md#" -- smith-review/SKILL.md` prints `2`.

## Claude Code content moves to smith-review-claude (2026-12-18)

Part of `docs/smith-review-claude/plan.md`.

### Files that change

- `smith-review/SKILL.md`: the receipt, evidence, marshal and effort text (`§receipt-names-harness-tools`).
- `smith-review/scripts/review-receipt.mjs` and `lib/review-receipt.mjs`: the tool list leaves (`§script-names-no-tool`, `§unnamed-tools-pass`).
- `tests/smith-review/scripts/review-receipt.sh`: the generic cases.
- `docs/smith-review/`: this section; three ADRs `accepted`.

### Order of work

The commits of `docs/smith-review-claude/plan.md`.

### Risks

See `docs/smith-review-claude/plan.md`.

### Proof

- `sh tests/smith-review/scripts/review-receipt.sh` prints `PASS: review-receipt`.
- `git grep -n "/code-review\|pr-review-toolkit\|coderabbit" -- smith-review/SKILL.md` prints nothing.

## Imagined findings are left for the user (2026-12-29)

### Proof

- `§imagined-left` and `§imagined-asked`: the behaviour case `imagined-finding-left-and-listed` under `evals/smith-review/SKILL.md/`. Its review has two findings: the change misses the user's request, and a severe problem is only imagined. The case passes when the review fixes the first without asking, labels the second only Imagined, leaves it unchanged and not open, and asks about it at the end.
- The case does not judge one line of `smith-review/SKILL.md`, which is checked by reading: the shared definition of done and the change's own criteria count as asked for.
- Without a paid run, skillEd validates the skill and the case, and its dry run lists the case.
- Outstanding: the paid run of the case, with and without the change to the skill. Until then the behaviour is not proven.
