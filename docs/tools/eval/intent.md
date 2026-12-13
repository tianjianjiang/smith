# Model evaluations — Intent

## Problem

Model evaluations sit inside `smith-ctx-claude/scripts/tests/` next to the
tests: eleven `*.live-eval.mjs` files, one `*.classifier-eval.sh` file, a
`records/` folder with what they measured, and four hook fixtures. The
skill-trigger evaluation keeps its prompt sets in
`smith-ctx-claude/evals/skill-trigger/`, and the behaviour-eval runner sits
in `smith-skills/scripts/`. There is no shared way to list or start them, no
decided home for the records they write, and a reader meets evaluations in a
folder that is named for tests although an evaluation is not a kind of
test: a test passes or fails on every run, an evaluation measures a model and
may cost money.

## Proposed outcome

- Every evaluation sits under a root `evals/` tree at the mirrored path of
  the file it evaluates, and the record it writes sits beside it.
- One entry point, `tools/eval/run.sh`, lists every evaluation with its
  record and runs one by its path.
- The test runner no longer meets an evaluation, so no evaluation is counted
  as a test.
- A reader can find the record of an evaluation from the evaluation, and the
  other way round, without a table.

## Affected users and systems

- A maintainer who runs an evaluation by hand, and the documents that name
  an evaluation or a record.
- `tools/test/run.sh` and the tests that read a record
  (`tests/smith-ctx-claude/scripts/enforce-clear.sh`).
- `smith-ctx-claude/scripts/skill-trigger-eval.mjs`, which reads its prompt
  sets from the new tree.
- `smith-ctx-claude/scripts/tests/erasing-calls.allowlist`, which names
  evaluation files by path.

## Constraints

- Tests and evaluations stay in separate trees, and no document calls an
  evaluation a kind of test.
- Moves keep history (`git mv`); every reference follows.
- The change is shown without a paid run: every record path resolves and
  the runner lists every evaluation. An evaluation that calls a model runs
  only on the owner's yes.
- A record keeps its content; its checksum still verifies after the move.

## Open questions

- The behaviour-eval runner reads its cases from a skill's own `evals/`
  folder, where none exist today. Whether those cases join the root `evals/`
  tree is not decided here; the runner is unchanged.
  2026-12-13: decided; the cases of skill `«skill»` live in
  `evals/«skill»/SKILL.md/`
  (`docs/smith-skills/scripts/behaviour-eval.mjs/adr/2026-12-13-cases-in-evals-tree.md`).

## Out of scope

- Removing `smith-router` and `skill-triggers.json`. The skill-trigger
  evaluation measures skill descriptions through the Skill tool listing and
  does not use the router, so it moves on its own.
- Retiring Ralph. The case file `smith-ralph.json` moves like the others.
- Running any live evaluation, and the failing tests 23 to 31 of
  `smith-ctx-claude/scripts/test-inject-plan.sh`, which fail at
  `origin/main` already.
- The shared libraries `smith-ctx-claude/scripts/lib/checkout-provenance.mjs`
  and `eval-profile-rules.mjs`; they have tests of their own and stay.
- Moving `skill-trigger-eval.mjs` and `behaviour-eval*` into `tools/eval/`
  (see `adr/2026-12-09-eval-runners-stay.md`).
