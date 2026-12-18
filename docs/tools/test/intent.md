# Intent: test tooling and tests on paths that say what they are

Author: repository owner. Status: accepted by the owner on 2026-11-22.

## Problem

`smith-ctx-claude/scripts/tests/` holds the test tooling and the tests side
by side. The runner `run-all.sh` sits beside its own test `run-all.test.sh`,
and the selector `test-deps.mjs` and its manifest `test-deps.json` sit among
the tests they select. A reader, human or model, cannot tell from a path
which file is a tool and which is a test. The tooling sits there only
because `run-all.sh` finds tests in its own folder.

Other skills keep their own `scripts/tests/run-all.sh`, each written
differently, and some skills have tests that no runner runs.

A test's name does not always say what it tests. `checkpoint-label.test.sh`
tests `lib-context.sh`; `enforce-clear-dispatch.test.sh` and
`enforce-clear.test.sh` both test `enforce-clear.sh`; and
`review-scope-alignment.test.sh` runs no code and only compares the
wording of a document with approved text.

Model evaluations, the `*.live-eval.mjs` and `*.classifier-eval.sh` files,
sit in the same folder as the tests and have no runner of their own.

## Proposed outcome

- Every path and name says what the file is, distinct from every other path
  and name.
- Tooling sits where its real scope is, and every test sits at the path
  that mirrors its subject and carries its subject's name.
- Evaluations belong in a root `evals/` tree of their own, apart from the
  tests, each at the path that mirrors its subject, run by a later
  `tools/eval/`. Moving them there is later work, which `plan.md` records
  among its problems for later stacks.
- The layout stays compatible with https://agentskills.io/specification and
  leaves a later move to independent Claude Code plugins possible.
- One runner runs every skill's tests, so a reader never meets two runners
  that carry the same name and run different tests.

## Affected users and systems

- The owner and every Claude Code session that runs, selects or checks the
  tests.
- Every skill folder that holds `scripts/tests/`.
- `README.md` and the reference documents that name test paths.
- Other sessions whose branches touch the same tooling and must rebase.

## Constraints

- Paths and names follow the owner's approved names; rejected names are
  never reused.
- Each change is one reason to change. A refactoring keeps observable
  behaviour and edits no test. A rename of a tool's file, command or
  variable changes its interface and is not a refactoring. Neither is a
  change that adds a seam, a place where behaviour can be altered without
  an edit at that place, in the sense of Michael Feathers, Working
  Effectively with Legacy Code, 2004: it adds a point of variation that
  was not there before.
- Evidence is a primary source quoted with its URL, or a measurement in this
  repository.
- This repository is public: no client name, private path or ticket key.
- Skills share code at run time, and removing that sharing is not part of
  this intent: a hook in `smith-ctx-claude/scripts/` imports
  `smith-git/scripts/lib/hook-utils.mjs`, for example. Sharing inside one
  collection is the ordinary case. https://github.com/addyosmani/agent-skills
  ships its skills as one plugin whose `hooks/`, `scripts/` and
  `references/` sit beside `skills/`, and its README says a per-skill
  install "copies only `skills/<name>/`, not the repo-level `references/`
  directory", read at commit 8c99fa36d900 on 2026-11-22. A move to
  independent plugins would first have to remove that sharing.

## Open questions

Added 2026-12-06, for stack three:

- Where do these documents belong? `docs/test-tooling/` mirrors no folder of
  the repository until stack four creates `tools/test/`.
- The name and folder of the `verify-` tool that replaces
  `media-and-reading.test.sh` and `review-scope-alignment.test.sh` (step 6)
  are for the owner to approve. Proposal: `smith-gh-pr/scripts/verify-wording.sh`
  with the data file `smith-gh-pr/scripts/approved-wording.txt`. The verb is
  `verify` by `spec.md` §names-say-what, and the folder is the one whose
  documents the approved text describes and that already holds
  `verify-stack-scope.sh`; the data file's name follows
  `smith-style/scripts/attribution-model-sources.txt`. Until the owner
  approves, both tests stay as they are.

Added 2026-12-06, for stack four step 1:

- Which of the fifteen tests that no file of the repository names (listed in
  `plan.md` "Stack four step 1") gets which subject, merged or renamed, and
  under what name? Until the owner approves names, they keep their paths and
  the runner runs them where they are.
- Does `spec.md` §references-resolve, "a change that moves or renames a
  tooling file", also cover a change that deletes one? This change reads it
  as covering deletion, since `list-folders.sh` is deleted, and searches for
  every path it names. The pull request names this reading.

Added 2026-12-09, for the move of these documents:

- Where do these documents belong? Answered: `docs/tools/test/`, the mirror
  of `tools/test/`, which stack four created. The documents of the selector
  `tools/test/select.mjs` sit in `docs/tools/test/select.mjs/`, as the
  documents of `smith-ctx-claude/scripts/inject-plan.sh` sit in
  `docs/smith-ctx-claude/scripts/inject-plan.sh/`.
  [2026-12-09-docs-mirror-tools-test](adr/2026-12-09-docs-mirror-tools-test.md)
  records the decision.

## Out of scope

Added 2026-12-06, for stack three:

- Tests whose name matches no file beside their subject and that stack three
  does not name, among them `enforce-clear-state.test.sh`,
  `enforce-clear-state-dispatch.test.sh`, `json-inputs.test.sh`,
  `json-string.test.sh`, `set-aside.test.sh`, `move-aside.test.sh`,
  `move-to-temp.test.sh`, `transcript-turns.test.sh`,
  `git-command-tokenizer.test.sh`, `run.test.sh`, `run-affected.test.sh`,
  `erasing-calls.test.sh`, `post-merge-pull-reminder.test.sh`,
  `branch-guard.test.sh`, `branch-name-guard.test.sh`,
  `atomic-hierarchical-names.test.sh`, `write-checkpoint-state.test.sh` and
  `basic-memory-citations.test.sh`. Some test a helper in a `lib/` folder
  or a tool under another name; stack four's runner names each one it
  rejects.

Added 2026-12-06, for stack four step 1:

- The nine local branches that add tests under `smith-ctx-claude/scripts/tests/`
  and `smith-skills/scripts/tests/` at today's paths. They are behind the
  default branch, their owner rebases them onto the moved layout later, and
  the move neither waits for them nor touches them.
- The `*.live-eval.mjs` and `*.classifier-eval.sh` files, the `records/`
  folder and `erasing-calls.allowlist` in `smith-ctx-claude/scripts/tests/`.
  They are evaluations and data, not tests, and `plan.md` "Problems recorded
  for later stacks" gives their move to `evals/` to a later stack.
  `smith-ctx-claude/scripts/tests/lib/move-aside.mjs` is a helper and moves.
- `smith-ctx-claude/scripts/test-inject-plan.sh` (stack five). The move
  only keeps its references right, and it is run by hand afterwards.
- The documents under `docs/«owner»/scripts/tests/` that other changes
  wrote beside the tests they describe. They keep their paths here.

Added 2026-12-09, for the move of these documents:

- `docs/skill-atomization/`: its path waits for the atomization gate.
- The evaluation tree: a later change builds `evals/` and `tools/eval/`.
- A change of what any document says beyond its paths and, for three
  decision records, their status.

## Move of these documents (2026-12-09)

### Problem

The documents of the test tooling sit in `docs/test-tooling/`, a folder that
mirrors no path of the repository, although the tooling is `tools/test/`.
A reader who knows a subject's path cannot derive the path of its
documents. The decision log `docs/test-tooling/design.md` holds two
decisions in one file, against the rule that one file holds one decision.
Three decision records still read `proposed` although the repository owner
ruled on them.

### Proposed outcome

- The documents of the folder `tools/test/` sit in `docs/tools/test/`, and
  the documents of `tools/test/select.mjs` in `docs/tools/test/select.mjs/`.
- The two decisions of `design.md` are decision records in
  `docs/tools/test/adr/`, and `design.md` no longer exists as a file.
- Every reference to the old folder follows the move.
- The three records read `accepted`: the test mirrors its subject, the
  fixtures mirror the tests, and the attribution test sits with its subject.

### Affected users and systems

Readers of these documents; the documents that cite them; the tests that
read documents (the full suite runs them).

### Constraints

Every moved file keeps its history. Decision records keep their body; only
their status changes. Dated history lines and commit-pinned links keep
their text.

## 2026-12-10: the affected-test run ignores the caller's git variables

### Problem

`tests/tools/test/run-affected.sh` builds fake repositories and runs the
change-based entry point against them. A caller that exports `GIT_DIR`,
`GIT_WORK_TREE`, `GIT_COMMON_DIR` or `GIT_INDEX_FILE`, as a git hook or a
worktree command does, steers those git calls to the caller's own repository.
Run with `GIT_DIR` set, the test committed into and reset the checkout that
ran it. The test already ignored three of the four variables for its
fixture commits; the entry point and the other fixture calls were not covered.
`tests/smith-preflight/scripts/verify-spawn-ledger.sh` already unsets all four.

### Proposed outcome

The test unsets the four variables before it builds or runs anything, so its
result does not depend on the caller.

### Affected users and systems

Anyone who runs the test from a hook, from `git worktree` commands or with
the variables set; the test `tests/tools/test/run-affected.sh`.

### Constraints

The test's other cases and the entry point itself do not change.

### Open questions

None.

### Out of scope

`tools/test/run-affected.sh`, whose caller `tools/test/run.sh` already
unsets three of them.

## 2026-12-16: the fifteen tests that no file names

### Problem

Fifteen tests (sixteen, counting `enforce-clear-orca-launch.test.sh`, which arrived later) keep the suffix `.test.sh` in the folders of their skills,
because no file of the repository carries their name and so no mirrored path
exists for them. `docs/tools/test/adr/2026-12-06-subjectless-tests-stay.md`
left them in place. On reading, eleven have a subject: a library, a hook, a
script, or a document. Seven of those eleven check a document and no code:
five search it for words, which is a check of text and not of behaviour, and
two compare its approved wording with a copy held inside the test.

### Proposed outcome

- A test that has a subject sits at that subject's mirrored path, or is a
  section of the test of its subject.
- A test that only searches a document is not kept. Wording that must hold
  is data that a tool checks. Any other check becomes a Proof command in the
  plan of the document's subject, or goes when it states no invariant.
- A test to which no existing file gives a subject stays where it is, and
  the plan says why.
- The list of the fifteen in `plan.md` and the list that `tools/test/run.sh
  --list` prints are the same, so no test is missing from either.

### Affected users and systems

Maintainers and agents who run the tests; the plans and specs of
`smith-checkpoint`, `smith-guidance`, `smith-standards`, `smith-skills` and
`smith-ctx-claude/scripts/on-session-compact.sh`, which name the erased
tests; the allowlist `smith-ctx-claude/scripts/tests/erasing-calls.allowlist`,
whose entries name a file by path.

### Constraints

- No name or path is invented: a moved test takes the path of an existing
  file, and a check with no such file stays.
- A test is erased only when its checks are covered by another test, carried
  as Proof commands, or stated here as no invariant.
- No skill text changes.

### Open questions

- `erasing-calls.test.sh` and `invisible-characters.test.sh` check the whole
  tree, each has documents named after it, and no file carries their name.
  They stay. Does either get a script of its own, so that it has a subject
  and moves? That needs a new script name for each, which is for the owner to
  approve.

### Out of scope

- The two tests above, with the evidence: `sh tools/test/run.sh --list`
  at `origin/main` before the Orca launch test arrived printed the same
  fifteen `.test.sh` paths as `plan.md` "Tests that keep their path"; both
  are among them.
- Any change of the runner or the selector: `tools/test/run.sh` still runs
  every `*.test.sh` that git lists, which the two need.
- The ctx-claude evaluations and `smith-ctx-claude/scripts/test-inject-plan.sh`.

## 2026-12-18: a test run keeps its scratch files in one folder it removes

### Problem

A run of the suite makes scratch folders and files in the user's temporary
folder: the runner's logs, the folders of the tests, the files of the scripts
the tests start. Nothing removes most of them, so each run leaves more
entries beside the entries of every other program, and the owner of the
machine cannot tell which of them a run made. On macOS the call that makes a
scratch folder without a name template ignores the setting that moves
temporary files, so a runner that points that setting at its own folder does
not catch the folders of the tests. A run that stops early, by an interrupt or
a termination signal, must not remove the folder as if every test had passed;
on macOS the first version of the runner did so, because the status the exit
handler saw was 0.

### Proposed outcome

- A run of the whole suite, of the affected tests, or of the behaviour
  evaluation makes one folder for itself and removes it only when every test
  passed. A run that fails or is stopped keeps the folder and prints its path.
- Every scratch folder or file that a test or a script a test starts makes
  lands inside that folder, so a passing run leaves no entry in the user's
  temporary folder.
- A new call that makes a scratch folder or file without a name template, in
  a test or in test tooling, fails a check before it can leave entries.
- A test that needs a short path still passes when the run's folder is one
  level deeper than the user's temporary folder, or says once why it cannot.

### Affected users and systems

Everyone who runs the tests locally; the test runner and the change-based
entry point; the behaviour evaluation; every test and test helper that makes
a scratch folder; four skill scripts that the tests start.

### Constraints

- Only the folder the run itself made is removed, and only after a fully
  passing run; nothing else is erased.
- No test may write directly in `/tmp`.
- The tests keep their cases; only where they put scratch files changes.

### Open questions

- A signal that stopped two earlier runs of the behaviour evaluation, exit
  status 144 of the wrapper that started it, was seen once and not traced.
  The suspected cause, that the evaluation sends a termination signal twice to
  a process id that may have been reused, cannot happen while the process is a
  child of the sending shell that has not been waited for. Five repeated runs
  on 2026-12-18 did not show it (`plan.md` "Risks" of this section), so it
  stays an untraced limit.

### Out of scope

- Removing the entries that earlier runs left in the user's temporary folder;
  another owner removes them.
- Writing evidence after every full run, which an open pull request changes in
  `tools/test/run.sh`; whichever change lands second rebases onto the other.
