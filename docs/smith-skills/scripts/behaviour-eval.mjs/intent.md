# Behaviour-eval runner — cases in the evals tree — Intent

## Problem

`smith-skills/scripts/behaviour-eval.mjs` reads the cases of a skill from
that skill's own `evals/` folder: `eval.yaml`, `baseline.eval.yaml`,
`arm-tree-fixture.txt`, `cases/` and `fixtures/`. No skill has such a folder. Every
other evaluation was moved to the root `evals/` tree at the mirrored path of
the file under evaluation, run from `tools/eval/`, and the question where
behaviour-eval cases go stayed open in `docs/tools/eval/intent.md`. A
behaviour case cannot be written in the place the runner expects without
breaking the rule that tests and evaluations have their own tree, and
`tools/eval/run.sh --list` does not name such a case file.

## Proposed outcome

- The runner reads the cases of skill `«skill»` from
  `evals/«skill»/SKILL.md/` of the head commit, the folder that already holds
  `skill-trigger.json`.
- The arm tree of each ref holds no copy of that folder.
- skillEd is not given `skill-trigger.json` as a case.
- `tools/eval/run.sh --list` prints each behaviour case file with its own
  kind.
- Usage text and messages name the new place.

## Affected users and systems

- A maintainer who writes or runs a behaviour evaluation.
- `smith-skills/scripts/behaviour-eval.mjs`, its test
  `tests/smith-skills/scripts/behaviour-eval.sh`, `tools/eval/run.sh` and its
  test `tests/tools/eval/run.sh`.
- The reviewer of the runner, which has a security boundary (egress, leak
  scan, environment).

## Constraints

- No refusal or check of the runner is weakened: the environment of skillEd,
  the egress chain, the leak scan, the checksums of the skillEd archive and
  the refusal of planted configuration files stay as they are.
- The arm-tree fixture folder must lie under the cases' `fixtures/`; a path
  outside is refused with exit 2 before skillEd starts.
- The move is shown without a paid or live run; the stub skillEd of the test
  is enough.
- Nothing else in `tools/eval/run.sh` changes.

## Open questions

None.

## Out of scope

- The case files of the branches `docs/skill-change-quality-assurance` and
  `feat/dialectic-subagent-mode`: each is a package of its own after this
  one merges.
- Moving the runner into `tools/eval/`: the proposed record
  `docs/tools/eval/adr/2026-12-09-eval-runners-stay.md` stays as it is.
- The older documents in
  `docs/smith-skills/scripts/tests/behaviour-eval.test.sh/`, a path that no
  longer mirrors the test file: nothing is added there.
- A paid live run of any behaviour evaluation.
