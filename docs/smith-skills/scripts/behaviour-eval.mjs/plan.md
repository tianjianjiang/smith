# Behaviour-eval runner — cases in the evals tree — Plan

How `spec.md` is made to hold; the decisions are in `adr/`. Where this plan
and `spec.md` disagree, `spec.md` wins and this file is corrected in the
same commit.

## Files that change

- `smith-skills/scripts/behaviour-eval.mjs`: the case names, the staging of
  the cases into the arm's skill folder, the exclusions of the ref's copy,
  the fixture check message, the usage text.
- `tests/smith-skills/scripts/behaviour-eval.sh`: fixtures put cases in
  `evals/«skill»/SKILL.md/`; new checks for BE-2 and BE-5.
- `tools/eval/run.sh`: one `case` line for the kind `behaviour`, and a guard
  that skips a file whose folder lies inside another evaluation's folder.
- `tests/tools/eval/run.sh`: a check for BE-7.
- `docs/tools/eval/intent.md`: the open question about the runner gets a
  dated line pointing to the accepted record.
- This folder (new).

## Order of work

1. Documents (this folder and the dated line in `docs/tools/eval/intent.md`),
   one commit.
2. Test first: the fixtures of `tests/smith-skills/scripts/behaviour-eval.sh`
   move to the new home; the old runner fails it. The check of
   `tests/tools/eval/run.sh` fails on the old lister.
3. The runner, then the lister, until both tests pass.
4. The suites named under Proof.

## Risks

- A case file that reaches the runner through a path outside the five names
  would be read by skillEd. Mitigation: only the five names are staged; the
  test holds `skill-trigger.json` and a stale file at the ref and at head.
- A weakened refusal. Mitigation: the existing cases of the test (egress,
  environment, leak scan, planted configuration files) run unchanged in the
  same file.
- The ref's copy of the cases folder leaks into the arm. Mitigation: the
  test lists the arm tree for it.

## Proof

- `sh tests/smith-skills/scripts/behaviour-eval.sh` fails on the old runner
  after the fixtures move and passes after the change.
- `sh tests/tools/eval/run.sh` prints PASS for each check, with the
  `behaviour` kind covered.
- `sh tools/eval/run.sh --list` exits 0 and `--check` exits 0.
- `node smith-skills/scripts/behaviour-eval.mjs --help` names
  `evals/«skill»/SKILL.md/`.
- `sh tools/test/run-affected.sh` passes.
- No paid or live run is made.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
