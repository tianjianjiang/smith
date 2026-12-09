# Model evaluations — Spec

An evaluation is a `*.live-eval.mjs` file, a `*.classifier-eval.sh` file or
a `skill-trigger.json` case file under `evals/`. It measures a model or an
app; it is not a test, and `tools/test/run.sh` never runs it. The test of
the runner is `tests/tools/eval/run.sh`.

## EV-1 Mirrored home

**EARS**: The repository shall keep each evaluation under `evals/` at the
mirrored path of the file it evaluates, in a folder named after that file.

- Given the live evaluation of the Stop hook `smith-ctx-claude/scripts/enforce-clear.sh`
- When `sh tools/eval/run.sh --list` runs
- Then the line for `evals/smith-ctx-claude/scripts/enforce-clear.sh/auto-context-reset.live-eval.mjs` is printed, and the classifier evaluation of
  `smith-ctx-claude/scripts/exit-plan-mode-guard.mjs` is printed under
  `evals/smith-ctx-claude/scripts/exit-plan-mode-guard.mjs/`.

## EV-2 Records beside

**EARS**: Where an evaluation writes a record, the record shall sit in the
folder of the evaluation, and `SHA256SUMS` of that folder shall list it.

- Given every folder under `evals/` that holds a record
- When `sh tools/eval/run.sh --check` runs
- Then every record listed in a `SHA256SUMS` exists with its recorded
  checksum, every `*.json` or `*.jsonl` record of the folder is listed, and
  the command exits 0.
- Given the evaluation `auto-context-reset.live-eval.mjs`
- When it is read
- Then its record path is the file `auto-context-reset.json` in its own folder.

## EV-3 One entry point lists every evaluation

**EARS**: When `tools/eval/run.sh --list` runs, it shall print one line per
evaluation with its record, and shall exit 0.

- Given the tree at this change
- When `sh tools/eval/run.sh --list` runs
- Then eleven live evaluations, one classifier evaluation and one line per
  skill-trigger case file are printed, each live evaluation with its record
  names, and no line names a path outside `evals/`.

## EV-4 Subjectless evaluations

**EARS**: Where an evaluation measures an app and no single file, its home
shall be the folder of the design it serves,
`evals/smith-ctx-claude/references/auto-context-reset/`.

- Given the evaluations of Orca, T3 Code and Claude Code behaviour
- When `--list` runs
- Then each of them is listed under that folder (decision:
  `adr/2026-12-09-eval-no-subject-home.md`).

## EV-5 Skill-trigger cases

**EARS**: The skill-trigger evaluation shall read the cases of skill
`smith-X` from `evals/smith-X/SKILL.md/skill-trigger.json`.

- Given the fake `claude` of `tests/smith-ctx-claude/scripts/skill-trigger-eval.sh`
- When the evaluation runs `--only smith-nuxt` from the working tree
- Then it reads `evals/smith-nuxt/SKILL.md/skill-trigger.json` and completes.

## EV-6 Existing runners are reached through the entry point

**EARS**: When `tools/eval/run.sh skill-trigger «arguments»` or
`tools/eval/run.sh behaviour «arguments»` runs, the entry point shall pass
the arguments unchanged to `smith-ctx-claude/scripts/skill-trigger-eval.mjs`
or `smith-skills/scripts/behaviour-eval.mjs`.

- Given a `node` stub first on `PATH` that prints its arguments
- When `run.sh behaviour --help` runs
- Then the stub's arguments are `smith-skills/scripts/behaviour-eval.mjs` and
  `--help`.

## EV-7 No paid run by default

**EARS**: While `SMITH_LIVE_CONTEXT_RESET_EVAL` is not `1`, running a live
evaluation through `tools/eval/run.sh «path»` shall print `SKIP` and exit 0
without starting a model.

- Given `SMITH_LIVE_CONTEXT_RESET_EVAL` unset
- When `run.sh evals/smith-ctx-claude/references/auto-context-reset/host-clear-reset.live-eval.mjs` runs
- Then the output starts with `SKIP:` and the exit code is 0.

## EV-8 Evaluations are not tests

**EARS**: The test runner shall not list any file under `evals/`.

- Given the tree at this change
- When `sh tools/test/run.sh --list` runs
- Then no line contains `/evals/` or ends in `-eval.mjs`, `-eval.sh` or
  `skill-trigger.json`, and the tests of the hook fixtures, now at
  `tests/evals/…`, are listed.

## EV-9 No stale path

**EARS**: No tracked file shall name `smith-ctx-claude/scripts/tests/records/`
or `smith-ctx-claude/evals/`, except the documents of this folder, the dated
documents of `docs/tools/test/`, and the plans of finished changes
`docs/.deprecated/`, `docs/smith-ctx-claude/plan.md` and
`docs/skill-atomization/plan.md`.

- Given the tree at this change
- When `git grep` searches for those two paths outside the files named above
- Then it finds nothing.
