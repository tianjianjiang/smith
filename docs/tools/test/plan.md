# Plan: test tooling layout (from intent.md 2026-11-22)

> How `spec.md` is made to hold; why, in `adr/2026-11-23-tools-and-tests-trees.md`. Where this
> plan and `spec.md` disagree, `spec.md` wins and this file is corrected in
> the same commit.

## Rules for cutting the work

- One reason to change per pull request, and one kind of change per pull
  request. The commit type follows the Angular definitions,
  https://raw.githubusercontent.com/angular/angular/main/contributing-docs/commit-message-guidelines.md:
  `docs` is "Documentation only changes"; `refactor` "neither fixes a bug
  nor adds a feature"; `test` is "Adding missing tests or correcting
  existing tests"; `build` covers "Changes that affect the build system".
- A refactoring keeps observable behaviour,
  https://martinfowler.com/bliki/DefinitionOfRefactoring.html, and stays
  apart from feature changes and bug fixes,
  https://google.github.io/eng-practices/review/developer/small-cls.html
  "Separate Out Refactorings". By the owner's rule it also stays apart from
  test changes, so that the unedited tests prove the behaviour kept.
- Each step leaves the suite green and every named path resolving, so a
  step that renames or moves a file carries every reference to it, however
  many files those are. Splitting such a step would leave broken paths on
  the default branch.
- At most four pull requests per stack, managed with `gh stack`. A later
  stack is planned in full only after the earlier one lands, from what it
  taught; the end of each stack is a checkpoint with the owner.
- Other skills' runners have no caller but documents, so they are replaced
  whole rather than strangled:
  https://learn.microsoft.com/en-us/azure/architecture/patterns/strangler-fig
  says the pattern might not be suitable when "You migrate a small system
  and replacing the whole system is simple." Their removal still lands with
  the replacement, because "If the contract phase is not executed you might
  end up in a worse state than you started",
  https://martinfowler.com/bliki/ParallelChange.html.
- Before every first push: `smith-secret-guard-local`, then `/smith-review`
  to convergence. Every branch name, commit message and pull request text is
  shown to the owner and written only on a yes.

## Files that change

Stack three: the tests and the one script named in its steps, with
`smith-preflight/SKILL.md`; step 4 adds the merged test; steps 5 and 6 add their files when they unblock.

Stack one, in `smith-ctx-claude/scripts/tests/`: `run-all.sh`,
`run-affected.sh`, `check-test-deps.sh`, `test-deps.mjs`, `test-deps.json`,
`run-all.test.sh` and `run-affected.test.sh`; and the documents that name
them: `README.md`, `smith-ctx-claude/REFERENCE.md`,
`smith-ctx-claude/references/HOOKS.md`,
`smith-ctx-claude/scripts/tests/records/README.md`,
`smith-ctx-claude/references/instruction-enforcement/plan.md` and
`smith-git/references/HOOKS.md`.

Stack four, in addition: every other `«skill»/scripts/tests/run-all.sh`, and
the documents that name them, among them
`smith-checkpoint/references/checkpoint-audit/plan.md`,
`smith-serena/references/HOOKS.md` and
`smith-standards/references/HOOKS.md`.

## Order of work

### Stack one: rename the test tooling inside smith-ctx-claude

Landed on the default branch as one pull request,
https://github.com/tianjianjiang/smith/pull/373.

1. `test(ctx-claude)!: rename the test tooling`
   - In place inside `smith-ctx-claude/scripts/tests/`, to the names
     approved in §names-say-what: `run-all.sh` to `run.sh`,
     `check-test-deps.sh` to `verify-self-containedness.sh`,
     `test-deps.mjs` to `select.mjs` with its command `select` renamed
     `tests`, `test-deps.json` to `hidden-reads.json`, and `run-all.test.sh`
     to `run.test.sh`; `run-affected.sh` and `run-affected.test.sh` keep
     their names. The tests keep `.test.sh` until they move, since the
     runner finds them by it.
   - Carries every reference named under "Files that change" and
     `RUNNER_FILES` in the selector. `smith-ctx-claude/references/HOOKS.md`
     names this runner and the `smith-standards` one in the same sentence;
     only the first changes here.
   - Renames the job count variable `RUN_ALL_JOBS` to `SMITH_TEST_JOBS`,
     and the runner test's closing line `PASS: run-all` to `PASS: run`.
   - Not a refactoring: a tool's file name, command and variables are its
     interface, and renaming them changes how a caller reaches it. The
     commit type is therefore `test`, marked `!` with a `BREAKING CHANGE:`
     footer that lists every old name with its new one.
   - Done when: §names-say-what, §references-resolve and §suite-stays-green
     hold.
   - Depends on: nothing. Size: M, mechanical.

Checkpoint after stack one: the pull request merged; the owner and the main
thread review what the stack taught and re-plan stack two.

### Stack two: the decision, the seam and several tests folders

Steps 1, 2 and 3 landed on the default branch as
https://github.com/tianjianjiang/smith/pull/377,
https://github.com/tianjianjiang/smith/pull/378 and
https://github.com/tianjianjiang/smith/pull/400.

1. `docs: record the test tooling layout decision`
   - Adds `docs/test-tooling/design.md` and this folder's `intent.md`,
     `spec.md` and `plan.md`.
   - Done when: the owner has approved their wording; every path they name
     for today's layout exists.
2. `test(ctx-claude): name the tests folder apart from the tooling`
   - `run.sh`, `run-affected.sh` and `verify-self-containedness.sh` set
     `TESTS` apart from `HERE`, and `select.mjs` reads `hidden-reads.json`
     and recognises runner edits from `TOOLING_FOLDER`;
     `run-affected.test.sh` stops hiding a failed copy of the tooling into
     its fake repository behind `2>/dev/null`. Both serve the separation of
     tooling from tests.
   - Done when: §suite-stays-green holds, a mutation of the seam makes the
     existing tests fail, and with a listed tooling source missing the test
     fails at the copy and names that source.
3. Run tests from several tests folders; the commit type is `test`, as for
   the rename and the seam, which change the same tooling. In addition to
   test files, the runner takes a tests folder as an argument and runs
   every `*.test.sh` in it, `--all` runs every test in every tests folder,
   and each log is named by the test's run index, while a failing test's
   `FAIL:` line names it by repository-relative path; the selector reads
   several tests folders. The runner learns the set of tests folders from
   `list-folders.sh`, which prints every `«skill»/scripts/tests/` folder
   that holds a `*.test.sh`, and `run-affected.sh` passes that set to the
   selector as arguments. Given no
   argument, the runner still runs the tests that the changes against the
   default branch affect.

Checkpoint after stack two: its pull requests merged; the owner and the main
thread review what the stack taught and re-plan stack three.

### Stack three: every test mirrors a subject

Each unit is its own pull request, one reason to change each, in a native
`gh stack` where the units are ready, before stack four makes the runner
fail on a test without a subject. Each unit keeps the suite green.

1. Rename the test that is named apart from its subject:
   `smith-gh-pr/scripts/tests/pr-body-template.test.sh` becomes
   `check-pr-body.test.sh`, after `check-pr-body.sh`, with
   `smith-gh-pr/scripts/tests/run-all.sh`.
2. Merge the tests that share the subject
   `smith-style/scripts/attribution.sh`: `smith-ctx-claude/scripts/tests/attribution.test.sh`
   and `smith-style/scripts/tests/attribution-core.test.sh` become one file,
   `smith-style/scripts/tests/attribution.test.sh`, in two sections, each in
   its own subshell because the two keep different settings.
3. Extract the probe. The live-state command of `smith-preflight/SKILL.md`
   that prints the review receipt verdict moves into
   `smith-preflight/scripts/verify-review-receipt.sh`, which the skill calls
   like `anchor-signatures.sh`; `smith-review/scripts/tests/preflight-probe.test.sh`
   moves to `smith-preflight/scripts/tests/verify-review-receipt.test.sh`
   and `smith-review/scripts/tests/run-all.sh` drops it. The skill's
   sentence about the stacked branch names the script. The probe's
   verdicts stay the same, which the moved test shows by running the old
   command and the script on a present, a missing and a stale receipt.
4. Merge `smith-ctx-claude/scripts/tests/checkpoint-label.test.sh`, which
   runs `lib-context.sh`, into `smith-ctx-claude/scripts/tests/lib-context.test.sh`,
   which already tests the same subject, as a second section in its own
   subshell.
5. Merge `enforce-clear-dispatch.test.sh` into `enforce-clear.test.sh`, the
   two tests of `smith-ctx-claude/scripts/enforce-clear.sh`, together with
   the two documents that name the merged test,
   `smith-ctx-claude/references/auto-context-reset/plan.md` and
   `smith-ctx-claude/scripts/tests/records/README.md`. Done 2026-12-06,
   after the hardening of `enforce-clear.sh` and its tests merged.
6. `media-and-reading.test.sh` and `review-scope-alignment.test.sh`, which
   run no code of the repository, become data that a new `verify-` tool
   checks. Waits for the owner to approve the tool's name and folder; the
   open question in `intent.md` gives the proposal.

Other tests that have no subject of their name are not part of this stack;
`intent.md` lists them, and stack four's runner names each one it rejects.

### Stack four: repository-root tooling and tests

Provisional.

1. Move the test tooling to `tools/test/` and every test to its mirrored
   path under `tests/`; the commit type is open, because `build` covers
   "the build system or external dependencies" and this is neither. Running
   the full suite, the runner runs every file under `tests/` whose mirrored
   subject exists and fails on any other file there; the test helpers of
   `smith-ctx-claude/scripts/tests/lib/`, `set-aside.sh`, `json-string.sh`
   and `json-inputs.sh`, which only `smith-ctx-claude` uses today, move to
   `tools/test/helpers/`, open to the tests of every owner, and test data
   to `tools/test/fixtures/«mirrored path»`. Since the new folder is not
   named `lib`, every tracked file that names the old folder or one of
   those helpers follows, whether it sources a helper, builds the folder
   or only names it, found by a search with a control term known to hit.
   On 3cd2f68 these include the selector, which treats `lib` beside the
   tooling as shared helpers (`SHARED_HELPER_FOLDER` at
   `smith-ctx-claude/scripts/tests/select.mjs:10`); the fake repositories
   of `run-affected.test.sh` in the same folder, which build `lib/` and
   `lib/helper.sh`; `smith-ctx-claude/references/HOOKS.md:1313`;
   `smith-ctx-claude/references/auto-context-reset/spec.md:299`;
   `smith-ctx-claude/scripts/test-inject-plan.sh` and the fixtures
   `dispatch-background-session-on-stop.sh` and `orca-stop-hook-clear.sh`;
   no runner runs `test-inject-plan.sh`, so it is run by hand after the
   move and must end with the same last line as before it. The step
   retires `smith-ctx-claude/scripts/tests/list-folders.sh`, since listing
   `tests/` then finds every test, and edits every tracked file that names
   it outside `docs/tools/test/`: on 3cd2f68, `run.sh:14` and `:32`,
   `run-affected.sh:12`, `verify-self-containedness.sh:17`, `select.mjs:9`,
   `run.test.sh:9` and `run-affected.test.sh:27`, `:948`, `:1013`, `:1161`
   and `:1164`, all under `smith-ctx-claude/scripts/tests/`, and
   `smith-ctx-claude/references/HOOKS.md:1274` and `:1313`. `README.md`,
   which says each hook's self-check is in its owning skill's
   `scripts/tests/`, follows the move.
   Neither folder may ever hold `.claude-plugin/plugin.json`, or a skills
   directory loads it as a plugin, since `~/.claude/skills` links to the
   repository root, https://code.claude.com/docs/en/plugins/loading.md.
2. Retire every skill's own `run-all.sh`; the commit type is open. Deletes
   the per-skill runners and repoints every reference document that names
   one in the same change, so §references-resolve holds;
   lands with the previous step through `gh stack merge`.

Checkpoint after stack four: §tooling-outside-tests and §one-runner hold on
the default branch.

### Stack five: tests no runner runs

Provisional, after stack four, whose runner decides what counts as a test.

- `smith-ctx-claude/scripts/test-inject-plan.sh` sits outside any tests
  folder, and nothing runs it.

2026-12-07: the file moved to `tests/smith-ctx-claude/scripts/inject-plan.sh`
and the runner runs it; Tests 23 to 31 are guarded and print a `SKIP` line,
and the Stop hook fixtures have tests. See `docs/smith-ctx-claude/scripts/inject-plan.sh/`.

### Problems recorded for later stacks

Each is a problem to plan, not a chosen fix.

- Some tests read the live repository instead of fixtures, so the selector
  needs hand-written declarations in `hidden-reads.json` that a reader
  cannot see in the code: `skill-lint.test.sh` lints every real `SKILL.md`
  at its end, and `correction-census.mjs`, `skill-claim-lint.mjs` and
  `skill-trigger-eval.mjs` take the repository root as a constant.
  `attribution.sh` runs the scripts that `attribution-model-sources.txt`
  lists. Done when every test's reads are visible to the scan, or each
  remaining declaration is justified on its own.
- The job count is read in two places, `run.sh` and
  `verify-self-containedness.sh`, and only the runner rejects an invalid
  value.
- `run-affected.sh` finds the repository and the tests from the folder it
  sits in, so `run-affected.test.sh` can test it only inside a fake
  repository that holds a copy of every tool, each listed by name: on
  3cd2f68, `run.sh`, `run-affected.sh`, `select.mjs`, `list-folders.sh` and
  `verify-self-containedness.sh`. Done when the test runs the tooling where
  it lives, with no copy.
- Model evaluations, the `*.live-eval.mjs` and `*.classifier-eval.sh`
  files, sit inside `smith-ctx-claude/scripts/tests/` with no shared
  runner; by `spec.md` §names-say-what they belong in the root `evals/`
  tree at the mirrored path of their subject, run by a later
  `tools/eval/`. The
  records they write under `records/` go with them, at a path not yet
  decided, and `enforce-clear.test.sh` reads one of those
  records. Done when every evaluation runs from one entry point and
  its records have a decided home. Done 2026-12-09: the evaluations, their
  records and `tools/eval/` are in `docs/tools/eval/`.

### Problems solved on 2026-12-07

- The job count: `tools/test/run.sh` is the only place that reads
  `SMITH_TEST_JOBS`; `tools/test/verify-self-containedness.sh` takes the
  validated count from `run.sh --jobs`. Contract:
  `docs/tools/test/select.mjs/spec.md` §one-job-count.

## Tracking

The task list of the working session and this file track the steps. A step
left for a later session is recorded as a Serena project memory, never as a
GitHub issue. A step is closed only on the owner's OK.

## Risks

- Other Claude Code sessions add tests and edit the tooling at today's
  paths. Each landed step is announced to every session that works on the
  tooling with its paths, names, branch and commit, so it rebases onto
  small steps, and stack four's move carries what has landed by then.
- A rename that misses one reference leaves a dead path in a document that
  agents read as instructions. The rename searches every old name with a
  control term known to hit.
- Since stack two's third step, `sh smith-ctx-claude/scripts/tests/run.sh
  --all` runs every skill's tests in parallel with `bash`, while most
  per-skill runners run them one after another with `sh`. Stack four
  repeats that run as an acceptance test.
- Once stack four moves the tooling away from the tests, gaps that the
  seam left harmless become real. Stack two's third step closed three of
  them in its acceptance cases, from `repo_with_two_folders` at
  `smith-ctx-claude/scripts/tests/run-affected.test.sh:942`: a selector
  that sits outside the repository asks for the full suite, the
  selector's `files` command refuses a tests folder argument, and those
  cases keep the tooling in `tools/test/`, apart from two tests folders.
  The older fake repository of that file, `repo_with_fakes`, still holds
  the tooling in its tests folder.
- Once the tooling reads more than one tests folder, any place that still
  reads one works on that folder alone. Stack two's third step made
  `list_every_test` in `run-affected.sh` and `testsToCheck` in
  `select.mjs`, the two such places that came with
  https://github.com/tianjianjiang/smith/pull/387, read every folder that
  `list-folders.sh` prints, and states the runner, the selector and the
  clean-tree checker over two folders in the cases above. No scripted
  search for other places that read one tests folder has run.

## Proof

- Refactoring steps: the existing tests pass unedited.
- The seam commit: the suite passes, and a mutation of the seam makes the
  existing tests fail.
- Every step: §suite-stays-green.
- Path changes: §references-resolve.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## Proof of stack three

- `sh smith-ctx-claude/scripts/tests/run.sh smith-gh-pr/scripts/tests/check-pr-body.test.sh smith-ctx-claude/scripts/tests/lib-context.test.sh smith-style/scripts/tests/attribution.test.sh smith-preflight/scripts/tests/verify-review-receipt.test.sh`
  prints `ALL PASS`; the same files under
  `sh smith-ctx-claude/scripts/tests/verify-self-containedness.sh` print
  `EVERY TEST PASSES WITH ITS DEPENDENCIES ALONE`.
- `smith-preflight/scripts/tests/verify-review-receipt.test.sh` prints
  `PASS: verify-review-receipt`: the script and the old command give the
  same verdict line for a present, a missing and a stale receipt.
- Step 5: the `PASS:` lines of `enforce-clear.test.sh` and
  `enforce-clear-dispatch.test.sh` at the commit before the merge, and of
  `enforce-clear.test.sh` after it, are the same set of cases in equal
  number, and the merged file ends with `PASS: enforce-clear`.
- A search of tracked files, leaving out `docs/tools/test/`, for
  `pr-body-template`, `attribution-core`, `checkpoint-label.test`,
  `preflight-probe` and `enforce-clear-dispatch.test`, with the
  control term `check-pr-body` known to hit, finds the control term and
  none of the others.

## Stack four step 1, planned 2026-12-06

The step lands as a native `gh stack` of layers, merged bottom-up. Each
layer leaves `sh tools/test/run.sh --all`, CI and
`tools/test/verify-self-containedness.sh` passing, and carries every
reference to what it moves. Moves are `git mv`; `list-folders.sh` leaves by
`git rm`, which git can undo. The commit type is `test`, as in stack one and
two: the move changes where tests and their tooling are found, and no
behaviour of a skill.

### Files that change

- Layer 2: `smith-ctx-claude/scripts/tests/run.sh`, `run-affected.sh`,
  `select.mjs`, `hidden-reads.json` and `verify-self-containedness.sh` move
  to `tools/test/`; `lib/set-aside.sh`, `json-string.sh`, `json-inputs.sh`
  and `move-aside.mjs` move to `tools/test/helpers/`; `list-folders.sh` is
  removed; the tests of these files (`run.test.sh`, `run-affected.test.sh`,
  `set-aside.test.sh`, `json-string.test.sh`, `json-inputs.test.sh`,
  `move-aside.test.sh`) move to `tests/tools/test/`. References follow:
  `.github/workflows/ci.yml`, `README.md`, `smith-ctx-claude/REFERENCE.md`,
  `smith-ctx-claude/references/HOOKS.md` and the other reference documents
  that name a moved file, `smith-ctx-claude/scripts/test-inject-plan.sh`,
  the two Stop hook fixtures, and every test that sources a helper.
- Layer 3: the tests of `smith-ctx-claude` that have a subject, to
  `tests/«owner of the subject»/«folder of the subject»/«subject name».sh`;
  their data from `fixtures/erase-guard/` to
  `tools/test/fixtures/smith-ctx-claude/scripts/erase-guard/`.
- Layer 4: the tests of `smith-checkpoint`, `smith-serena`, `smith-skills`
  and `smith-standards`, and the `run-all.sh` of each skill, retired in the
  layer that moves its last test; the documents that name them follow.
- Layer 5: the tests of `smith-gh-pr`, `smith-git`, `smith-preflight`,
  `smith-review`, `smith-style`, `smith-axiom-identifier` and
  `smith-szz`; the data of `smith-gh-pr`
  (`fixtures/`) to `tools/test/fixtures/smith-gh-pr/scripts/`; the
  `run-all.sh` of `smith-gh-pr` and `smith-review`.
- Layer 6: the tests that other changes added at today's paths while the
  stack was open and that have a subject, `mark-session-restart.sh` and
  `write-reload-flag.sh` of `smith-ctx-claude`; references that those
  changes added to moved paths.

### Order of work

1. This layer: `intent.md`, `spec.md` and this plan, with the decisions in
   `adr/`.
2. Layer 2, test first: the cases of `tests/tools/test/run.sh` and
   `tests/tools/test/run-affected.sh` for §runner-rejects-subjectless,
   §runner-finds-every-test and §deleted-test-reported fail on the old
   runner, then the runner changes. The runner takes its tests from
   `tests/` and from every `*.test.sh` that git lists, which is what
   `list-folders.sh` did through a list of folders, so the tests that
   no layer has moved yet still run, and the file is removed here. The
   runner alone lists tests (`run.sh --list`), so a selector that fails
   cannot stop the full suite; `run-affected.sh` and
   `verify-self-containedness.sh` ask it, and `select.mjs tests` takes the
   tests as arguments in place of tests folders.
3. Layers 3 to 6: `git mv` per test, then repoint the paths that the test
   builds from `HERE`: the subject, the data and the repository root. A
   test keeps every case and every assertion.
4. After layer 5, `smith-*/scripts/tests/` holds only the fifteen tests
   below, the evaluations with their records and fixtures, and
   `erasing-calls.allowlist`, which is the data of one of the fifteen, and no
   `lib/` folder holds a test helper.

### Tests that keep their path

Fifteen tests have no subject that carries their name, among them tests that
check a document or exercise several scripts. Naming a subject for each,
merging those that share one, or turning them into data is for the owner to
approve (`intent.md` open questions). They stay where they are and keep the
suffix `.test.sh`, and the runner runs them wherever git lists them:
`smith-checkpoint/scripts/tests/basic-memory-citations.test.sh`,
`smith-checkpoint/scripts/tests/write-checkpoint-state.test.sh`,
`smith-ctx-claude/scripts/tests/enforce-clear-state.test.sh`,
`smith-ctx-claude/scripts/tests/enforce-clear-state-dispatch.test.sh`,
`smith-ctx-claude/scripts/tests/erasing-calls.test.sh`,
`smith-ctx-claude/scripts/tests/hooks-registration.test.sh`,
`smith-ctx-claude/scripts/tests/inject-plan-sweeps.test.sh`,
`smith-ctx-claude/scripts/tests/move-to-temp.test.sh`,
`smith-ctx-claude/scripts/tests/on-session-clear-set-aside.test.sh`,
`smith-gh-pr/scripts/tests/media-and-reading.test.sh`,
`smith-gh-pr/scripts/tests/review-scope-alignment.test.sh`,
`smith-guidance/scripts/tests/locator-pointer.test.sh`,
`smith-preflight/scripts/tests/invisible-characters.test.sh`,
`smith-standards/scripts/tests/locator-pointer.test.sh` and
`smith-skills/scripts/tests/atomic-hierarchical-names.test.sh`.
Until they move, §tooling-outside-tests holds for every test that has a
subject.

### Risks

- A test that builds a path from `HERE` breaks when it moves. Each moved test
  runs alone, then through the runner, then through the clean-tree checker.
- The nine local branches of other work add tests at today's paths; their
  owner rebases them. The move does not wait for them. Tests that other
  merged changes add at today's paths while the stack is open go in a last
  layer of the stack, or stay among the fifteen when no file carries their
  name.
- A reader of a document that names an old path follows a dead path. Every
  old path is searched, with a control term known to hit, leaving out
  `docs/tools/test/` and every `fixtures/` folder.
- A search for places that read one tests folder (§references-resolve of
  layer 2) is scripted once for the whole step: `git grep` for
  `list-folders`, `scripts/tests`, `TESTS`, `SHARED_HELPER_FOLDER` and
  `TEST_SUFFIX` in the tooling, with `list_every_test` as the control term.

### Proof of stack four step 1

- `sh tools/test/run.sh --all` prints `ALL PASS`, on each layer.
- `sh tools/test/verify-self-containedness.sh` on the files that a layer
  moves prints `EVERY TEST PASSES WITH ITS DEPENDENCIES ALONE` or the
  skipped variant of §suite-stays-green.
- `git ls-files tools tests | grep -c 'plugin.json'` prints `0`.
- `git ls-files | grep -c list-folders` prints `0`, and a search of tracked
  files for `list-folders`, leaving out `docs/tools/test/`, finds nothing.
- `bash smith-ctx-claude/scripts/test-inject-plan.sh` ends with the same
  `Results:` line as on the default branch before the step, and each Stop
  hook fixture sets aside its arming file as §unrun-script-still-works says.
  Tests 23 to 31 of that script fail on the default branch already, and
  this step neither fixes nor changes that: before and after layer 2 it
  prints `Results: 211/220 passed, 9 failed`.


## Move of the documents, planned 2026-12-09

Spec: `spec.md` "Move of the documents, 2026-12-09". Intent: `intent.md`
"Move of these documents (2026-12-09)". The pull request is one move, made
with `git mv`.

### Files that change

- `docs/test-tooling/layout/{intent,spec,plan}.md` to
  `docs/tools/test/`, and `docs/test-tooling/layout/adr/` to
  `docs/tools/test/adr/`.
- `docs/test-tooling/path-selection/` to `docs/tools/test/select.mjs/`,
  which documents `tools/test/select.mjs`; its record `one-job-count`, whose
  subject is `run.sh` and `verify-self-containedness.sh` in `tools/test/`,
  goes to `docs/tools/test/adr/`, and its `adr/` folder and README are not
  kept.
- `docs/test-tooling/design.md` to
  `docs/tools/test/adr/2026-11-23-tools-and-tests-trees.md` (ADR-001), with
  ADR-002 as the new `docs/tools/test/adr/2026-12-06-attribution-test-home.md`
  and the new `docs/tools/test/adr/2026-12-09-docs-mirror-tools-test.md`.
- The documents that cite the old folder:
  `docs/skill-atomization/plan.md`, `docs/smith-ctx/intent.md`,
  `docs/smith-gh-pr/references/REVIEW-WORKFLOW.md/intent.md`,
  `docs/smith-skills/intent.md`, `docs/smith-skills/plan.md`,
  `docs/smith-szz/intent.md`, `docs/smith-szz/plan.md`,
  `docs/smith-ctx-claude/scripts/inject-plan.sh/plan.md` and its
  `adr/2026-12-07-test-at-first-subject.md`.

### Order of work

1. Commit the extended intent, spec and plan, moved to their new path.
2. Commit the move of the rest, the decision records and the references.
3. Run the proof, then ship.

### Risks

- A reference missed: `git grep` after the move finds it.
- A decision record body changed by the move: `git diff -M` shows only
  its status line and, for the former `design.md`, its restructuring.
- A link that breaks between the two folders: the `README.md` of each
  `adr/` folder holds a relative link to the conventions file, which the
  move rewrites.

### Proof

- `git ls-files docs/test-tooling` prints nothing.
- `git grep -n 'docs/test-tooling'` prints only dated history lines,
  commit-pinned links and the documents of this move.
- `git log --follow --oneline -- docs/tools/test/intent.md` reaches the
  commit that created `docs/test-tooling/layout/intent.md`; the same for
  each moved file.
- `grep -H '^status:' docs/tools/test/adr/*.md` prints the statuses that
  `spec.md` §status-accepted names.
- `sh tools/test/run.sh --all` prints `ALL PASS`.

## Caller git variables, planned 2026-12-10

### Files that change

- `tests/tools/test/run-affected.sh`
- this folder

### Order of work

1. The test re-runs itself under the four variables pointed at an empty
   repository; with the unset line left out it fails with `fatal: not a git
   repository`.
2. The unset line goes in, after that case, as in
   `tests/smith-preflight/scripts/verify-spawn-ledger.sh`.

### Risks

- The case runs the whole test twice, about three seconds more.

### Proof

- `sh tests/tools/test/run-affected.sh`: prints `PASS: run-affected`.
- The same file with its unset line replaced by `:` prints `FAIL: this test
  must pass when the caller exports git variables`.

### Definition of done

What the repository requires of every change: the quality gates of
`smith-dev`, a `smith-preflight` GO, and a converged `smith-review` with its
receipt.
