# Test tooling layout — Spec (the contract)

> The *why* lives in `intent.md`; the decision and its alternatives in
> `adr/2026-11-23-tools-and-tests-trees.md`. This file states what must hold; how and in which
> order it is made to hold belongs in `plan.md`.

Vocabulary: verification asks whether an object meets its stated
specification, and validation, or fitness, asks whether it serves the
intended use; both are questions about one named object. The definition is
in `smith-validation/SKILL.md` "Fitness Versus Verification" on the branch
`feat/vet-command`, not yet on the default branch, and follows IEEE
1012-2016, https://standards.ieee.org/ieee/1012/5609/, on whether products
"conform to the requirements" and whether "the product satisfies its
intended use and user needs". Applied here, each check names its object:
- The selector's own test, against a fake repository with known answers,
  verifies the selector against its rules.
- The clean-tree checker verifies each test against the stated rule that it
  passes with only its declared files. Its results also serve as validation
  of the selector, whose intended use is that a change never skips a test
  it affects; the checker's name follows its object, the test.

Test tooling means the runner, the change-based entry point, the selector,
the selector's hidden-read declarations, the folder lister and the
clean-tree checker. Before the move a test file is a `*.test.sh` file, the
only kind the runner finds, and a `*.test.mjs` file runs only when a
`*.test.sh` file runs it; after the move, a test file
is a file under `tests/` whose mirrored subject exists, and `tests/` holds
nothing else. An evaluation is a `*.live-eval.mjs` or `*.classifier-eval.sh`
file.

## §tooling-outside-tests

**EARS (Easy Approach to Requirements Syntax)**: The repository shall keep
its test tooling only in `tools/test/` and its tests only in the root
`tests/` tree, each test at the mirrored path of its subject.

**GWT (Given-When-Then)**:
- Given the default branch after the move
- When `tools/test/`, `tests/` and every `smith-*/` folder are listed
- Then `tools/test/` holds only test tooling, the test helpers open to
  the tests of every owner in `tools/test/helpers/` and test data in
  `tools/test/fixtures/«mirrored path»`; every file under `tests/` is a
  test at `tests/«owner»/«path of its subject inside the owner»`, so if
  the repository root holds a `lib/` folder of shared code that belongs
  to no skill, its tests sit in `tests/lib/`; and no `smith-*/` folder
  holds a test file or a tooling file

**GWT**:
- Given a file under `tests/` whose mirrored subject does not exist
- When the runner runs the full suite
- Then the runner fails and names that file

## §one-runner

**EARS**: When a reader runs the repository's tests, the repository shall
offer one runner, `tools/test/run.sh`, in a folder that belongs to no
skill.

**GWT**:
- Given the default branch after the move
- When the runner runs the full suite
- Then it runs every test under `tests/`, and no file named `run-all.sh`
  exists in any `smith-*/` folder

## §names-say-what

**EARS**: Every tooling file shall carry a name that says what it does, and
no name shall be one the owner rejected.

Rules the owner set:
- A tool's name is a verb from `run`, `select`, `verify` and `validate`,
  then its object; a data file's name is a noun phrase.
- `test` and `tests` are nouns only, and a name inside `tools/test/` leaves
  them out, since the folder says it.
- A test carries its subject's name and is told apart only by its mirrored
  path under `tests/`, with no prefix such as `verify-` or `validate-` and,
  once there, no compound extension.

Approved, by role:
- Folder: `tools/test/`, and later `tools/eval/` for the evaluation runner,
  whose evaluations sit in the root `evals/` tree at the mirrored path of
  their subject, as tests sit in `tests/`.
- Test helpers open to the tests of every owner: `tools/test/helpers/`,
  which takes what `smith-ctx-claude/scripts/tests/lib/` holds today.
- Runner: `run.sh`; it runs the tests it is given. Given none, it runs the
  tests that the changes against the default branch affect, and `--all`
  runs the full suite, as the owner chose on 2026-11-18.
- Change-based entry point: `run-affected.sh`.
- Selector: `select.mjs`, with the commands `tests` and `files`.
- Hidden-read declarations: `hidden-reads.json`.
- Clean-tree checker: `verify-self-containedness.sh`.
- Folder lister, until stack four step 1 retires it: `list-folders.sh`,
  kept by the owner on 2026-11-25 although it breaks the verb rule.
- Job count variable: `SMITH_TEST_JOBS`.

Rejected by the owner: `verify-selection.sh`, `select-tests.validation.sh`,
`run-tests-execution.test.sh`, `run-tests-selection.test.sh`, `test-deps`
in any new name; `run-all.sh` for a runner that `run-affected.sh` calls with
a subset; `inputs` as the checker's object, a plural that reads as
machinery; `self-containment`, which carries another meaning; and
`hermeticity`.

**GWT**:
- Given a change that names or renames a tooling file
- When its new name is compared with the approved and rejected names
- Then it is an approved name, or one the owner approved for that change,
  and never a rejected one

## §references-resolve

**EARS**: Every path that `README.md` or a reference document names for
test tooling shall exist.

**GWT**:
- Given a change that moves or renames a tooling file
- When tracked files are searched for the old path, alongside a control
  term known to hit, leaving out `docs/tools/test/` and every
  `fixtures/` folder
- Then the old path is found nowhere and the control term is found

The documents under `docs/tools/test/` record the old paths as history,
and fixtures are test data, such as the pull request bodies in
`smith-gh-pr/scripts/tests/fixtures/` that quote a runner path; neither is a
reference a reader follows.

## §suite-stays-green

**EARS**: After each change, the tests it affects shall pass through the
runner, and the clean-tree checker shall report each new or changed test
passing with its dependencies alone.

**GWT**:
- Given any change of this work, checked out
- When the runner runs the tests the change affects, and the clean-tree
  checker checks the new or changed tests
- Then the runner prints `ALL PASS`, and the checker exits with status 0,
  printing `EVERY TEST PASSES WITH ITS DEPENDENCIES ALONE` or, when a test
  skips in the repository too,
  `EVERY TEST THAT RAN PASSES WITH ITS DEPENDENCIES ALONE; SKIPPED TESTS WERE NOT CHECKED`

## §refactoring-keeps-tests

**EARS**: When a change is a refactoring, the existing tests shall pass with
no edit to them. A rename of a tool's file, command or variable changes its
interface and is not a refactoring, and neither is a change that adds a
seam, a place where behaviour can be altered without an edit at that place.

**GWT**:
- Given a change whose commit type is `refactor`
- When its diff is listed
- Then it edits no test file, renames no tooling file, command or
  variable, and adds no seam, and the suite passes

## §test-has-subject

**EARS**: Every test that stack three touches shall carry the name of the
file it tests, and a test file shall hold the tests of one subject only.

**GWT**:
- Given the default branch after steps 1 to 4 of stack three
- When `check-pr-body.sh`, `smith-style/scripts/attribution.sh`,
  `lib-context.sh` and `verify-review-receipt.sh` are each looked up in the tests folder of
  their owner
- Then each has one `«name».test.sh` there, and no file named
  `pr-body-template.test.sh`, `attribution-core.test.sh`,
  `checkpoint-label.test.sh` or `preflight-probe.test.sh` exists

**GWT** (step 5 of stack three, added 2026-12-06):
- Given the default branch after step 5 of stack three
- When `enforce-clear.sh` is looked up in `smith-ctx-claude/scripts/tests/`
- Then it has one `enforce-clear.test.sh` there, and no file named
  `enforce-clear-dispatch.test.sh` exists

## §merged-tests-keep-cases

**EARS**: When tests that share a subject are merged, the merged test shall
run every case of both and pass.

**GWT**:
- Given the merged `smith-style/scripts/tests/attribution.test.sh` or
  `smith-ctx-claude/scripts/tests/lib-context.test.sh`
- When it runs
- Then it ends with `PASS: attribution` or `PASS: lib-context`, and a
  failing case in either section makes it exit 1

**GWT** (step 5 of stack three, added 2026-12-06):
- Given `smith-ctx-claude/scripts/tests/enforce-clear.test.sh` and the two
  files it replaces, run at the commit before the merge
- When the `PASS:` lines of the two old files together are counted and
  listed, and the same is done for the merged file
- Then the counts are equal and the lists hold the same cases, and the
  merged file ends with `PASS: enforce-clear`

## §probe-is-script

**EARS**: Where a `SKILL.md` runs a live-state command that decides a check,
the command shall be a script of the skill, the skill shall call that
script, and the script shall print the verdict that the command printed.

**GWT**:
- Given `smith-preflight/SKILL.md` and a fixture repository with a present,
  a missing and a stale review receipt
- When the line of the skill that calls `verify-review-receipt.sh` runs, with
  the profile folder set and with it unset, and the former command runs
  beside it
- Then both print the same `review-converged` line for each receipt: `PASS`
  for the present one, `FAIL` for the missing and the stale one

**GWT**:
- Given `smith-preflight/SKILL.md`
- When the lines that name `verify-review-receipt.sh` are counted
- Then there is one, in the form of a live-state probe

## Stack four step 1

Added 2026-12-06. A subject is the file of the repository whose name,
without its extension, is the test's name, in the folder that the test's
folder mirrors. A test is a file under `tests/`; the runner starts a `.sh`
test with `sh` and a `.mjs` test with `node`.

### §tests-mirror-subjects

**EARS**: The repository shall hold each test that has a subject at
`tests/«owner»/«path of the subject's folder inside the owner»/«subject name».«extension»`,
where the extension is `sh` or `mjs`, with no `.test` before it.

**GWT**:
- Given the default branch after this change
- When the files under `tests/` are listed
- Then each is `tests/«folder»/«name».sh` or `.mjs` and `«folder»/«name».«any extension»`
  exists in the repository, and for `tests/smith-style/scripts/attribution.sh`
  the subject is `smith-style/scripts/attribution.sh`.

### §runner-rejects-subjectless

**EARS**: If a file under `tests/` has no subject, or an extension other
than `sh` and `mjs`, the runner shall fail and name that file before it
runs any test.

**GWT**:
- Given a fake repository whose `tests/smith-x/scripts/orphan.sh` has no
  `smith-x/scripts/orphan.*`
- When the runner runs the full suite
- Then it exits 1 and prints a line that holds `tests/smith-x/scripts/orphan.sh`,
  and no test ran.

### §runner-finds-every-test

**EARS**: When the runner runs the full suite, it shall run every file under
`tests/` and every `*.test.sh` file elsewhere in the repository that git
lists, and no listing of tests folders shall exist.

**GWT**:
- Given a fake repository with one test under `tests/smith-x/scripts/`, one
  `smith-y/scripts/tests/old.test.sh` and one `deep/er/folder/odd.test.sh`
- When the runner runs the full suite
- Then it runs all three, and `tools/test/list-folders.sh` does not exist.

### §deleted-test-reported

**EARS**: When a change deletes a test, the selector shall report the
deleted path as a deleted test, also when no test remains in its folder.

**GWT**:
- Given a fake repository whose only test under `tests/smith-x/scripts/` is
  deleted by the change
- When the selector runs the `tests` command on the change
- Then its output names the deleted path.

### §helpers-and-fixtures-apart

**EARS**: The repository shall keep the test helpers open to the tests of
every owner in `tools/test/helpers/`, and the data of a test in
`tools/test/fixtures/«owner»/«path of the test's folder inside the owner»/«path inside the test's data»`.

**GWT**:
- Given the default branch after this change
- When `tools/test/helpers/` is listed
- Then it holds `set-aside.sh`, `json-string.sh`, `json-inputs.sh` and
  `move-aside.mjs`, and `smith-ctx-claude/scripts/tests/lib/` does not exist.

### §no-plugin-in-test-folders

**EARS**: Neither `tools/test/` nor `tests/` shall hold a file
`.claude-plugin/plugin.json`.

**GWT**:
- Given the default branch after this change
- When tracked files are listed for `tools/test/.claude-plugin/plugin.json`
  and `tests/.claude-plugin/plugin.json`
- Then neither exists.

### §unrun-script-still-works

**EARS**: When test helpers move, `smith-ctx-claude/scripts/test-inject-plan.sh`,
which no runner runs, shall print the same `Results:` line, and each Stop
hook fixture in `smith-ctx-claude/scripts/tests/fixtures/` that sources
`set-aside.sh` shall still set aside the file that arms it.

**GWT**:
- Given the default branch before and after this change
- When `bash smith-ctx-claude/scripts/test-inject-plan.sh` runs on each,
  `orca-stop-hook-clear.sh` runs with `SMITH_PROBE_ARM_FILE` naming an
  existing file and `ORCA_CLI_COMMAND` set to `true`, and
  `dispatch-background-session-on-stop.sh` runs with an existing file as its
  first argument and a stub `claude` first on `PATH`
- Then both runs of the script end with the same `Results:` line, and after
  each fixture the arming file no longer exists.

## Move of the documents, 2026-12-09

Requirement ids `§docs-mirror-tools-test`, `§one-decision-one-file`,
`§references-follow-move` and `§status-accepted`. The decision is
`adr/2026-12-09-docs-mirror-tools-test.md`.

### §docs-mirror-tools-test

**EARS**: The documents about the folder `tools/test/` shall sit in
`docs/tools/test/`, and the documents about `tools/test/select.mjs` shall
sit in `docs/tools/test/select.mjs/`; no folder `docs/test-tooling/` shall
exist.

**GWT**:
- Given the default branch after this change
- When `git ls-files docs/test-tooling` runs, and `git ls-files
  docs/tools/test` runs
- Then the first prints nothing, and the second lists `intent.md`,
  `spec.md`, `plan.md` and `adr/` in `docs/tools/test/`, and the same three
  files in `docs/tools/test/select.mjs/`

### §one-decision-one-file

**EARS**: Each decision of the former `docs/test-tooling/design.md` shall be
a decision record in `docs/tools/test/adr/`, and `design.md` shall not exist.

**GWT**:
- Given the default branch after this change
- When `ls docs/tools/test/adr` runs
- Then it lists `2026-11-23-tools-and-tests-trees.md` and
  `2026-12-06-attribution-test-home.md`, and no `design.md` exists under
  `docs/tools/test/`

### §references-follow-move

**EARS**: Every reference to `docs/test-tooling/` outside a dated history
line shall name the new path, and every moved file shall keep its history.

**GWT**:
- Given the default branch after this change
- When `git grep -n 'docs/test-tooling'` runs, and `git log --follow` runs
  on each moved file
- Then the first finds only dated history lines, commit-pinned links and
  the documents of this move, which name the old folder to record the
  move, and the second reaches the commit that created the file at its old path

### §status-accepted

**EARS**: The records `2026-12-06-tests-mirror-subjects`,
`2026-12-06-fixtures-mirror-tests`, `2026-12-06-attribution-test-home` and
`2026-12-09-docs-mirror-tools-test` shall read `status: accepted`, and
`2026-12-06-subjectless-tests-stay` shall read `status: proposed`.

**GWT**:
- Given the default branch after this change
- When `grep -H '^status:' docs/tools/test/adr/*.md` runs
- Then four records read `accepted`, and `2026-11-23-tools-and-tests-trees`
  and `2026-12-06-subjectless-tests-stay` read `proposed`

## §caller-git-variables

**EARS**: The test `tests/tools/test/run-affected.sh` shall give the same
result whatever git variables its caller exports, and shall never write to a
repository other than its own fixtures.

**GWT**:
- Given a second, empty repository and the variables `GIT_DIR`,
  `GIT_WORK_TREE`, `GIT_COMMON_DIR` and `GIT_INDEX_FILE` all pointing at it
- When the test runs under those variables
- Then it prints `PASS: run-affected`, and the second repository still has no
  commit.

## Placement of the subject-less tests, 2026-12-16

Requirement ids `§wording-verified`, `§merged-sections-run`,
`§no-document-search-test`, `§two-keep-paths` and `§status-superseded`. The
decisions are `adr/2026-12-16-subjectless-tests-placed.md` and
`adr/2026-12-16-wording-as-data.md`.

### §wording-verified

**EARS**: The approved wording of `smith-gh-pr/SKILL.md`,
`smith-gh-pr/references/REVIEW-WORKFLOW.md` and `smith-review/SKILL.md` shall
be data in `smith-gh-pr/scripts/approved-wording.txt`, and
`smith-gh-pr/scripts/verify-wording.sh` shall exit non-zero and name the check
when a phrase is missing, a phrase that must be absent is present, an exact
text differs, a first heading differs, a document cannot be read, or a line of
the data is malformed.

**GWT**:
- Given the repository, and planted documents that each differ in one of
  those ways
- When `sh tests/smith-gh-pr/scripts/verify-wording.sh` runs the tool on
  each
- Then the tool exits 1 and names the failing check for each planted
  document, exits 0 on the repository, and exits 2 with no argument

### §merged-sections-run

**EARS**: Where a test is merged into the test of its subject, each of its
cases shall run in a section of that test and fail it when a case fails.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/lib-context.sh`,
  `tests/smith-checkpoint/scripts/write-checkpoint.sh`,
  `tests/smith-ctx-claude/scripts/enforce-clear.sh` and
  `tests/smith-ctx-claude/scripts/on-session-clear.sh`
- When each runs
- Then the first prints `PASS: move-to-temp` and `PASS: inject-plan-sweeps`
  before `PASS: lib-context`, the second prints the `PASS:
  write-checkpoint-state` lines before `PASS: write-checkpoint`, the third
  prints the lines of the `enforce-clear-state`, `-dispatch` and `-orca-launch`
  sections before `PASS: enforce-clear`, the fourth
  prints `PASS: on-session-clear-set-aside`, and each exits 0

### §no-document-search-test

**EARS**: No test shall only search a document for words; the checks of such
a test shall be data of a tool, Proof commands in the plan of the document's
subject, or stated as no invariant.

**GWT**:
- Given the default branch after this change
- When `git ls-files 'smith-*/scripts/tests/*.test.sh'` runs, and the Proof
  of each owning `plan.md` dated 2026-12-16 runs
- Then the first prints only the two paths of §two-keep-paths, and each
  Proof prints what the plan says

### §two-keep-paths

**EARS**: `erasing-calls.test.sh` and `invisible-characters.test.sh` shall
keep their paths, and the runner shall run them.

**GWT**:
- Given the default branch after this change
- When `sh tools/test/run.sh --list | grep -c '\.test\.sh$'` runs
- Then it prints `2`, and `sh tools/test/run.sh --all` prints `ALL PASS`

### §status-superseded

**EARS**: The record `2026-12-06-subjectless-tests-stay` shall read
`status: superseded` and name `2026-12-16-subjectless-tests-placed` in
`superseded-by`; this replaces its `proposed` of §status-accepted.

**GWT**:
- Given the default branch after this change
- When `grep -H '^status:\|^superseded-by:' docs/tools/test/adr/2026-12-06-subjectless-tests-stay.md` runs
- Then it prints `status: superseded` and the new record's id

## Per-run scratch folder, 2026-12-18

Requirement ids `§run-folder-removed-on-pass`, `§run-folder-kept-otherwise`,
`§scratch-under-tmpdir`, `§bare-mktemp-fails` and `§short-path-test`. The
decisions are `adr/2026-12-13-per-run-scratch-folder.md` and
`adr/2026-12-18-explicit-mktemp-template.md`. The helper and the check have
their own documents in `docs/tools/test/helpers/scratch.sh/` and
`docs/tools/test/mktemp-calls.test.sh/`.

### §run-folder-removed-on-pass

**EARS**: When `tools/test/run.sh`, `tools/test/run-affected.sh` or
`tests/smith-skills/scripts/behaviour-eval.sh` ends with status 0, it shall
remove the scratch folder it made for itself and no other entry.

**GWT**:
- Given an empty folder as `TMPDIR` and a repository whose tests all pass
- When `sh tools/test/run.sh --all` ends
- Then its status is 0 and `TMPDIR` holds no entry.

Carried by `tests/tools/test/run.sh` (`scratch-passing`),
`tests/tools/test/run-affected.sh` and `tests/smith-skills/scripts/behaviour-eval.sh`.

### §run-folder-kept-otherwise

**EARS**: If a test fails, or the run receives HUP, INT or TERM, then
`run.sh`, `run-affected.sh` and `behaviour-eval.sh` shall keep the folder,
print `kept the scratch folder «path»`, and exit with a non-zero status, 129,
130 and 143 for HUP, INT and TERM.

**GWT**:
- Given an empty folder as `TMPDIR` and a repository with one failing test
- When `sh tools/test/run.sh --all` ends, or is sent TERM during a test
- Then it exits non-zero, `TMPDIR` holds exactly one folder, and the output
  names that folder's path.

Carried by `tests/tools/test/run.sh` (`scratch-failing`, `scratch-interrupted`).

### §scratch-under-tmpdir

**EARS**: While `TMPDIR` names a folder, every test and every script that a
test starts shall make its scratch folders and files inside it, with the
template of `tools/test/helpers/scratch.sh` or the same template written out.

**GWT**:
- Given a run whose `TMPDIR` is a folder made for it
- When `sh tools/test/run.sh --all` ends with every test passing
- Then the user's temporary folder holds no entry that the run made.

Carried by the full run recorded in `plan.md` of this section, and by
`§bare-mktemp-fails` for the calls that would leave the folder.

### §bare-mktemp-fails

**EARS**: If a file in a tests folder or in `tools/test/` calls `mktemp`,
`mktemp -d` or `mktemp -t` without a name template and the call is not in
`tools/test/mktemp-calls.allowlist`, then `tools/test/mktemp-calls.test.sh`
shall fail and name the file and line.

**GWT**:
- Given the planted calls of `tools/test/fixtures/mktemp-calls/planted.tsv`
- When `sh tools/test/mktemp-calls.test.sh` runs
- Then it prints one `UNALLOWED` line for each unlisted call and ends with
  `PASS` only when none is left and no allowlist line is stale.

Carried by `tools/test/mktemp-calls.test.sh`.

### §short-path-test

**EARS**: While `TMPDIR` is one folder level deeper than the user's temporary
folder, `tests/smith-axiom-identifier/scripts/verify-anchors.sh` shall make
its gpg home where the agent socket path is at most 104 bytes, and if the
path cannot fit it shall fail once, naming the path, its length and the
limit.

**GWT**:
- Given `TMPDIR` set to a folder one level below the user's temporary folder
- When `sh tests/smith-axiom-identifier/scripts/verify-anchors.sh` runs
- Then it prints no `FAIL` line.

Carried by the padded-`TMPDIR` command of `plan.md` "Proof" in this section.
