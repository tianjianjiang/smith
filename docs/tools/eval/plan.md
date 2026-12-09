# Model evaluations — Plan

How `spec.md` is made to hold; the decisions are in `adr/`. Where this plan
and `spec.md` disagree, `spec.md` wins and this file is corrected in the
same commit.

## Files that change

Moved with `git mv` (all from `smith-ctx-claude/scripts/tests/` unless
named):

- `auto-context-reset.live-eval.mjs`, `auto-context-reset-conditions.live-eval.mjs`,
  `stop-transcript-tool-calls.live-eval.mjs`, their records, the fixture
  `fixtures/copy-transcript-on-stop.sh`, and the two `records/*.jsonl`
  samples go to `evals/smith-ctx-claude/scripts/enforce-clear.sh/`.
- `exit-plan-mode-guard.classifier-eval.sh` goes to
  `evals/smith-ctx-claude/scripts/exit-plan-mode-guard.mjs/`.
- `host-clear-reset`, `orca-clear-reset`, `orca-launch-variants`,
  `orca-session-reset-conditions`, `orca-terminal-identity`,
  `t3-fresh-context`, `chat-cli-sync` and `background-dispatch-fresh-session`
  (all `.live-eval.mjs`), their records and the fixtures
  `orca-stop-hook-clear.sh`, `orca-report-hook-environment.sh` and
  `dispatch-background-session-on-stop.sh` go to
  `evals/smith-ctx-claude/references/auto-context-reset/`.
- `smith-ctx-claude/evals/skill-trigger/smith-X.json` goes to
  `evals/smith-X/SKILL.md/skill-trigger.json`.
- The tests of the two moved fixtures go to the mirror of their new path
  under `tests/evals/`.
- `records/README.md` is split by home into a `README.md` beside each group;
  `records/SHA256SUMS` into one `SHA256SUMS` per home.

Edited: the `RECORD_PATH` and fixture paths and relative imports of each
moved evaluation; `smith-ctx-claude/scripts/skill-trigger-eval.mjs`
(case folder); `tools/test/hidden-reads.json`;
`smith-ctx-claude/scripts/tests/erasing-calls.allowlist`;
`tests/smith-ctx-claude/scripts/enforce-clear.sh` and
`tests/smith-ctx-claude/scripts/skill-trigger-eval.sh` (paths);
the documents that name a moved path (`git grep` finds them), and the
note of `docs/tools/test/plan.md` that records the decided home.

New: `tools/eval/run.sh`, its test `tests/tools/eval/run.sh`.

## Order of work

1. Documents (this folder), one commit.
2. Test first: `tests/tools/eval/run.sh` (EV-1 to EV-8) fails because
   `tools/eval/run.sh` does not exist.
3. `git mv` of every file above, then fix paths until the existing tests
   pass again.
4. `tools/eval/run.sh` until its test passes.
5. Rewrite every reference; `git grep` for the old paths (EV-9).
6. `tools/test/run.sh --all`.

## Risks

- A moved evaluation resolves a path from `HERE` that no longer holds
  (`../enforce-clear.sh`, `../lib/…`, the checkout root depth). Mitigation:
  each file is read for `HERE`, and `node --check` runs on all of them; the
  `SKIP` run of each shows it loads.
- A record's checksum changes. Mitigation: records are moved, not edited;
  `shasum -a 256 -c` runs in every folder.
- `erasing-calls.test.sh` fails on a path in its allowlist. Mitigation: the
  allowlist rows are rewritten in the same commit.
- A live evaluation runs by mistake. Mitigation: it needs
  `SMITH_LIVE_CONTEXT_RESET_EVAL=1`; no step here sets it.

## Proof

- `sh tests/tools/eval/run.sh` prints PASS for each of EV-1 to EV-8.
- `sh tools/eval/run.sh --list` prints eleven live evaluations, one
  classifier evaluation and the skill-trigger case files.
- `sh tools/eval/run.sh --check` exits 0 (every `SHA256SUMS` verifies).
- `sh tools/test/run.sh --list | grep evals/` prints only the fixture
  tests under `tests/evals/`, none of an evaluation.
- `git grep -n 'scripts/tests/records\|smith-ctx-claude/evals'` finds nothing outside the files `spec.md` EV-9 names.
- `sh tools/test/run.sh --all` passes.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
