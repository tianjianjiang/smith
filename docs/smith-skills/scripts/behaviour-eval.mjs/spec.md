# Behaviour-eval runner — cases in the evals tree — Spec

Authoritative code: `smith-skills/scripts/behaviour-eval.mjs`. Its test is
`tests/smith-skills/scripts/behaviour-eval.sh`; the lister is
`tools/eval/run.sh`, tested by `tests/tools/eval/run.sh`. Decisions:
`adr/2026-12-13-cases-in-evals-tree.md`, `adr/2026-12-13-cases-staged-in-arm.md`.

## BE-1 Cases home

**EARS**: When the runner builds an arm for skill `«skill»`, it shall read
`eval.yaml`, `baseline.eval.yaml`, `arm-tree-fixture.txt`, `cases/` and `fixtures/`
from `evals/«skill»/SKILL.md/` of the head commit and from no other place.

- Given head holds `evals/smith-fixture/SKILL.md/eval.yaml` and
  `smith-fixture/evals/eval.yaml` with other text
- When the runner runs for `smith-fixture`
- Then skillEd is given the text of the first file, and the second is not
  in the arm.

## BE-2 Arm tree holds no copy

**EARS**: The arm tree of each ref shall hold no file of
`evals/«skill»/SKILL.md/` and none of `«skill»/evals/` from that ref, and
only the five names of BE-1 from head shall be staged into the skill folder's
`evals/`.

- Given the ref holds `evals/smith-fixture/SKILL.md/stale.yaml`, and head
  holds `skill-trigger.json` beside `eval.yaml`
- When skillEd starts in the arm
- Then `evals/` of the skill folder lists `eval.yaml` and not `stale.yaml`
  nor `skill-trigger.json`, and `evals/smith-fixture/SKILL.md` is absent from
  the arm tree.
- Given head holds `evals/smith-fixture/SKILL.md/cases/one.yaml`
- When skillEd starts in the arm
- Then `evals/cases/one.yaml` of the skill folder holds its text, so an
  `eval.yaml` that lists `evals/cases/one.yaml` finds it.

## BE-3 skillEd call

**EARS**: The runner shall start skillEd with the skill folder as working
folder and call `validate --skill .`, then `validate`, `run --dry-run` and
`run` with the eval file `evals/eval.yaml` or, for the baseline arm when
head holds one, `evals/baseline.eval.yaml`, relative to that folder.

- Given head holds a baseline case file for `smith-fixture`
- When the baseline arm runs
- Then `arms.txt` names `eval-file=evals/baseline.eval.yaml` and the four
  skillEd calls hold the arguments of `tests/smith-skills/scripts/behaviour-eval.sh`.

## BE-4 Arm-tree fixture

**EARS**: Where `evals/«skill»/SKILL.md/arm-tree-fixture.txt` names a folder,
the runner shall fill it with the tree of the arm's ref, without the cases
folder, if the folder lies under the staged `evals/fixtures/`; otherwise it
shall refuse with exit 2 before skillEd starts.

- Given the file names `evals/fixtures/repos/tree`
- When the runner runs
- Then that folder holds the ref's tree and the head's fixture files, and no
  `evals/«skill»/SKILL.md`.
- Given the file names `evals/fixtures/../../../outside`
- When the runner runs
- Then it exits 2, the message names `arm-tree-fixture.txt`, skillEd is not
  started and nothing is written outside.

## BE-5 No cases

**EARS**: If head holds no `eval.yaml` in `evals/«skill»/SKILL.md/`, the
runner shall refuse with exit 2 before skillEd starts, naming that folder.

- Given a skill folder with no case folder at head
- When the runner runs for it
- Then it exits 2, names `evals/«skill»/SKILL.md`, and skillEd is not
  started.

## BE-6 Text names the new place

**EARS**: The usage text and every message that names the place of the cases
shall name `evals/«skill»/SKILL.md/`.

- Given `--help`
- When it prints
- Then it names `evals/«skill»/SKILL.md/` and not `«skill»/evals`.

## BE-7 Listing

**EARS**: When `tools/eval/run.sh --list` runs, it shall print each
`evals/*/SKILL.md/eval.yaml` and `evals/*/SKILL.md/baseline.eval.yaml` as a
line of kind `behaviour`.

- Given a tracked `evals/x/SKILL.md/eval.yaml` and `baseline.eval.yaml`
- When `--list` runs
- Then each is printed as `behaviour`, its path, `-`, and the file
  `skill-trigger.json` beside them keeps kind `skill-trigger`.
- Given the same files again at
  `evals/x/SKILL.md/fixtures/evals/y/SKILL.md/`, nested in a fixture
- When `--list` runs
- Then none of them is printed.
- Given `evals/.deprecated/x/SKILL.md/eval.yaml` and `skill-trigger.json`
- When `--list` runs
- Then both are printed, because their folder lies in no other evaluation's
  folder.

## BE-8 Skill named twice

**EARS**: When a skill is named more than once, the runner shall build its
arms as when it is named once and shall not fail on the staged folder.

- Given `smith-fixture smith-fixture` as the skill arguments
- When the runner runs with the stub skillEd
- Then it exits 0.
