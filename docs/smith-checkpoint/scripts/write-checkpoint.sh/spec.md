# Spec: write-checkpoint.sh messages about moved files

> The code is `smith-checkpoint/scripts/write-checkpoint.sh`; the tests are in
> `tests/smith-checkpoint/scripts/write-checkpoint.sh`, case T6.

## §moved-aside-wording

**EARS**: When an identical worktree memory is moved out of the worktree, the
script shall print `Moved aside duplicate worktree memory: «name»` on stderr and
shall count it as `set aside` in the line `Relocated worktree memories: moved
«n», set aside «n», renamed «n»` of the Reload block; it shall not use the word
`Removed` for it.

**GWT**:
- Given worktree memories `a.md`, `b.md`, `c.md`; the primary has `b.md`
  identical and `c.md` different
- When the script runs
- Then stderr holds `Moved aside duplicate worktree memory: b.md`, holds no
  `Removed duplicate`, and the Reload block has `moved 1, set aside 1, renamed 1`

## §no-temp-folder

**EARS**: If an identical worktree memory cannot be moved aside because
`mktemp -d` fails or the move fails, then the script shall print `Error: could
not move aside the identical worktree memory «path»`, the counts so far and
`no backend was written`, leave the file in place, call no backend, and exit 1.

**GWT**:
- Given an identical `dup.md` in the worktree and in the primary checkout, and
  a `mktemp` that fails for `-d`
- When the script runs
- Then the exit status is 1, stderr holds the error and `no backend was
  written`, `dup.md` is still in the worktree, and no backend argument file
  exists

## §backup-warning-wording

**EARS**: If an old backup cannot be moved aside, then the script shall warn
`could not move old backup aside` and continue.

**GWT**:
- Given more backups than the number kept, and a failing move
- When the script prunes
- Then the warning names the backup and says it could not be moved aside

The first two scenarios are carried out by the tests; the third is a wording
change of a branch that the tests do not run.

## 2026-12-17: retry with `at=`

> The code is `smith-checkpoint/scripts/write-checkpoint.sh`; the tests are in
> `tests/smith-checkpoint/scripts/write-checkpoint.sh`, cases R1 to R10. The
> heading form is `ENTRY_HEADING_PATTERN` in the script.

## §retry-skip-held

**EARS**: Where `at=«timestamp»` is given, when a backend's newest entry has
the heading `## «timestamp»`, the script shall not write that backend, and
shall write the other backend, so that each backend holds that heading once.

**GWT**:
- Given Serena's newest entry is `## «T»` and Basic-Memory holds no entry of it
- When the script runs with `at=«T»`
- Then Serena is not written, Basic-Memory is written once with `## «T»`, and
  each store holds one entry headed `## «T»`

Cases R1 (both hold it: nothing written, exit 0), R2 (only Serena holds it),
R3 (only Basic-Memory holds it) and R4 (neither: both written) carry the four
combinations.

## §retry-first-checkpoint

**EARS**: Where `at=«timestamp»` is given and a backend has no prior document,
the script shall write that backend with the heading `## «timestamp»`.

**GWT**:
- Given a label no backend holds
- When the script runs with `at=«T»`
- Then both stores hold one entry headed `## «T»` (R5)

## §retry-no-foreign-rollback

**EARS**: If Basic-Memory fails after the script skipped Serena, then the script
shall leave Serena's document as it is and exit 1.

**GWT**:
- Given Serena holds `## «T»` and Basic-Memory's write fails
- When the script runs with `at=«T»`
- Then Serena's store is unchanged and the exit status is 1 (R6)

## §retry-malformed-at

**EARS**: If `at=` is not of the form `YYYY-MM-DDThh:mm:ss±hh:mm`, then the
script shall exit 1 with `Error: at=`, before any backend is read or written.

**GWT**:
- Given `at=2026-12-17T10:00:00+0900` (offset without a colon)
- When the script runs
- Then the exit status is 1, stderr holds `Error: at=`, and no backend was
  called (R7; also a value with a trailing newline and `at=--help`)

## §retry-heading-printed

**EARS**: When the script starts a write, it shall print on stderr
`Checkpoint entry heading: «timestamp» (retry with at=«timestamp»)`; if a
restore fails, the error shall also print `rerun with at=«timestamp»`.

**GWT**:
- Given a run
- When it starts
- Then stderr holds the line with the timestamp that heads the entry (R8)
- Given a Serena restore that fails
- When the script exits 1
- Then stderr holds `rerun with at=«T»` for the `T` of that run (R9)

R10: when `at=«T»` is given and this run wrote Serena, a Basic-Memory failure
still rolls Serena back to its prior document.

## 2026-12-24: parallel writes

> The code is `write_both_backends` in
> `smith-checkpoint/scripts/write-checkpoint.sh`; the tests are in
> `tests/smith-checkpoint/scripts/write-checkpoint.sh`. This section replaces
> the order "Serena, then Basic-Memory" of the other sections, and R6 and R10
> above now hold in both directions.

## §parallel-write

**EARS**: When the script writes a checkpoint, it shall write Serena and
Basic-Memory in parallel, and shall report the result after both have
finished.

**GWT**:
- Given two writes that each wait for the other to have started
- When the script runs
- Then both succeed and it exits 0

## §parallel-rollback

**EARS**: If one backend fails, then the script shall restore the document
this run wrote to the other backend, shall name the failed backend and the
outcome of each restore, and shall exit 1. A backend skipped by `at=` shall
not be rolled back.

**GWT**:
- Given a Serena write that fails and a Basic-Memory write that succeeds
- When the script runs
- Then Basic-Memory holds its prior document, or no note on a first
  checkpoint, and the exit status is 1
- Given a rollback that fails
- When the script exits 1
- Then stderr names the preserved backup and `rerun with at=«timestamp»`
- Given `at=«T»` with Basic-Memory already holding `## «T»`, and a Serena
  write that fails
- When the script runs
- Then Basic-Memory is not written

## §parallel-both-fail

**EARS**: If both backends fail, then the script shall name both and exit 1.

**GWT**:
- Given both writes fail
- When the script runs
- Then stderr holds `Serena write failed` and `Basic-Memory write failed`

## §parallel-kept-prior

**EARS**: The script shall restore Serena from the prior document it holds in
memory, not from the backup file.

**GWT**:
- Given a Serena backup that is emptied or made unreadable during the run, and
  a Basic-Memory write that fails
- When the script runs
- Then Serena holds its prior document

## §parallel-writer-died

**EARS**: If the Serena write ends without a complete result, then the script shall name
the backup folder, shall roll Basic-Memory back and shall exit 1.

**GWT**:
- Given a Serena writer that is killed during its write, or whose result file
  is cut short
- When the script runs
- Then stderr says to check Serena, names the backup folder and says
  `rerun with at=«timestamp»`, Basic-Memory holds its prior document, and the
  exit status is 1

## 2026-09-17: moved from `smith-checkpoint/references/checkpoint-state-integrity/spec.md`

### Checkpoint state integrity — Spec (the contract)

> The *why* lives in `intent.md`; the procedure in `smith-checkpoint/SKILL.md`.
> Sections §S0-§S2 describe the Basic-Memory layout the script assumes; the
> migration that produces it is a manual runbook (`plan.md`, "Order of work"
> step 0), not code in this repository.

#### §S0 one-config-many-projects

**EARS (Easy Approach to Requirements Syntax)**: The system shall select a
Basic-Memory *project* by name inside one config directory
(`~/.basic-memory/config.json`) and shall never
choose, set, or compare a config directory.

**GWT (Given-When-Then)**:
- Given one `config.json` listing projects `main`, `smith`, `sat`, `elu`
  with pairwise-disjoint `path` values
- When `write-checkpoint.sh` runs in any repository
- Then every Basic-Memory CLI call it makes selects its store with at most
  a `--project <name>` argument, and the script contains no reference to
  `BASIC_MEMORY_CONFIG_DIR` or `BASIC_MEMORY_HOME` other than the check in
  §S2
- And every such call goes through `basic_memory_tool`, which runs the
  installed `basic-memory tool`, never `uvx`; `SKILL.md` Runtime
  prerequisites "Basic-Memory version" documents that install and its 1.0
  minimum

#### §S1 project-from-settings

**EARS**: When the primary checkout (parent of `git rev-parse
--git-common-dir`; `$PWD` outside git) contains
`.claude/settings.local.json` or `.claude/settings.json` with a non-empty
`.basicMemory.primaryProject`, the system shall pass `--project <value>` to
every Basic-Memory read and write unless `BASIC_MEMORY_MCP_PROJECT` is set
(§S2); the local file wins over the shared file; when neither sets it, the
system shall pass no `--project` argument.
If a settings file exists but cannot be parsed, or its `primaryProject` is
not a string, the system shall exit 1 naming the file before any backend
call.

**GWT**:
- Given a worktree of a repository whose primary checkout has
  `settings.local.json` with `primaryProject: "smith"` and `settings.json`
  with `primaryProject: "other"`
- When the script runs from the worktree
- Then `bm_read.argv` and `bm.argv` (recordings of the test shim that
  stands in for the `basic-memory` executable) both contain
  `--project smith`
- Given a repository with neither key
- When the script runs
- Then no `--project` argument is passed and the Reload block reports
  `project: (default)`

#### §S2 environment-lock-and-retired-variables

**EARS**: If `BASIC_MEMORY_CONFIG_DIR` or `BASIC_MEMORY_HOME` is set, the
system shall exit 1 before any backend call, naming the variable, its
value, and the three possible sources (a repository `settings.local.json`
not yet migrated, a profile launcher not yet migrated, a stale shell
export). If `BASIC_MEMORY_MCP_PROJECT` is set and the repository's
`primaryProject` is set to a different name, the system shall exit 1
naming the conflict. Where `BASIC_MEMORY_MCP_PROJECT` is set and
`primaryProject` is unset, the system shall pass no `--project` and shall
report the locked name.

Rationale (basic-memory 1.1.0, checked 2026-12-18; first verified
2026-09-17 against 0.22.1): the resolver honours the environment lock before
any explicit `--project` ([project_resolver.py#line=52,59](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/project_resolver.py#line=52,59)), so passing one would make every report lie
about the destination; a retired config-directory variable pointing at a
deleted directory makes the config silently create a fresh store with `main`
([config_models.py#line=957,961](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/config_models.py#line=957,961)), and one pointing at a surviving old directory makes
`--project <name>` fail with "Project not found: '<name>'"
(`resolve_project_identifier`, [project_router.py#line=559,560](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/api/v2/routers/project_router.py#line=559,560); checked 2026-12-18 with
`basic-memory tool read x --project nosuch --local`).

**GWT**:
- Given `BASIC_MEMORY_CONFIG_DIR=/x` in the environment
- When the script runs
- Then exit 1, stderr names `BASIC_MEMORY_CONFIG_DIR=/x` and the three
  sources, and no `serena_read.argv` or `bm_read.argv` exists
- Given `BASIC_MEMORY_MCP_PROJECT=elu` and a repository whose
  `primaryProject` is `smith`
- When the script runs
- Then exit 1, stderr says the environment lock `elu` conflicts with
  `primaryProject smith` (wrong profile for this repository), no backend argv
- Given `BASIC_MEMORY_MCP_PROJECT=elu` and a repository with no
  `primaryProject`
- When the script runs
- Then no `--project` is passed and the Reload block reports
  `project: elu (locked by BASIC_MEMORY_MCP_PROJECT)`

#### §S3 worktree-header-and-resume

**EARS**: When the checkpoint runs inside a linked git worktree
(`git rev-parse --git-dir` differs from `--git-common-dir`), the entry
header shall contain `**Worktree**`, `**Branch**`, `**Primary**` lines with
absolute paths and a `**Resume**` line reading `EnterWorktree
path=<worktree-abs> before any file edit`; in a plain checkout the header
shall contain `**Git**: <branch> @ <short-sha>, <n> uncommitted file(s)`
and no worktree lines; outside git, neither.

**GWT**:
- Given `.claude/worktrees/wt` on branch `wt` of a repository at `$R`
- When a checkpoint with a body is written from `$R/.claude/worktrees/wt`
- Then the Serena memory content contains `**Worktree**: \`$R/.claude/worktrees/wt\``,
  `**Branch**: wt`, `**Primary**: \`$R\``, and `**Resume**: EnterWorktree path=$R/.claude/worktrees/wt before any file edit`,
  and the Serena CLI call names `$R` as the project (existing #220 invariant)
- Given a plain checkout
- When a checkpoint is written
- Then the header has `**Git**` and none of the four worktree lines

#### §S4 relocate-worktree-serena-memories

**EARS**: While the checkpoint runs inside a linked worktree whose
`.serena/memories/` contains `*.md` files and the primary checkout has
`.serena/project.yml`, the system shall, before any backend write (creating
`.serena/memories/` in the primary checkout if absent),
move each file to the primary checkout (`mv` when absent there; move the
worktree copy aside into a new temporary folder when byte-identical; `mv` as
`<name>__from_worktree_<worktree-basename>.md` when different, choosing the
first unused `_2`, `_3`, … suffix when that name is taken), printing
one stderr line per file and a count line in the Reload block; it shall
never overwrite any file in the primary checkout, shall exit 1 when a
comparison itself fails, never touch `project.yml`, `cache/`, or
non-`.md` files, and shall skip everything with a warning when the primary
checkout has no `.serena/project.yml`. While the worktree's
`.serena/memories/` resolves to the same physical directory as the primary
checkout's (a symlinked `memories/` or a symlinked `.serena/`), the system
shall move, set aside and rename nothing and print no relocation line.

The remaining rules apply only while the worktree's `.serena/memories/`
contains `*.md` files and the primary checkout has `.serena/project.yml`;
without either, the earlier rules return first. If the primary checkout's
`.serena/memories` is a symbolic link whose target does not exist or cannot
be reached, if it exists without being a directory, or if it is absent and
cannot be created, the system shall exit 1 before any backend write, naming
the path and stating that the worktree memories were left in place and no
backend was written. The first two of these are checked before the
worktree's own directory is examined, so they stop the run whatever that
directory resolves to; the third is reached only when the memories are the
worktree's own. While the worktree's
`.serena/memories/` resolves to any directory other than
`<worktree>/.serena/memories` itself and other than the primary checkout's
(a link leading outside the worktree, or to another directory inside it),
the system shall move, set aside and rename nothing, print one warning naming
the resolved directory, and still write the checkpoint. If that directory
cannot be resolved to a physical path the system shall do the same, with a
warning that says so instead of naming a directory.

**GWT**:
- Given worktree memories `a.md`, `b.md`, `c.md`; primary has `b.md`
  identical and `c.md` different
- When the script runs
- Then primary holds `a.md`, `b.md` (unchanged bytes), `c.md` (unchanged
  bytes), `c__from_worktree_wt.md`; the worktree memories directory holds
  none of `a/b/c`; its `project.yml` is intact; stderr has three per-file
  lines; the Reload block has `Relocated worktree memories: moved 1,
  set aside 1, renamed 1`
- Given the primary checkout has no `.serena/project.yml`
- When the script runs
- Then no file moves and stderr has `Warning: primary checkout <abs> is not
  a Serena project; <n> worktree memories left in place`
- Given the primary checkout has `.serena/project.yml` but no
  `.serena/memories/` directory
- When the script runs
- Then the directory is created and the worktree memories are moved into it
- Given the primary holds `keep.md` and `other.md`, and the worktree's
  `.serena/memories` (or its whole `.serena`) is a symlink to the primary's
- When the script runs from the worktree
- Then both files keep their bytes, the symlink stays, stderr has no
  per-file relocation line, and the Reload block has no `Relocated worktree
  memories` line
- Given the worktree's `.serena/memories` is a symlink to a directory that
  holds `ext.md` and is neither the worktree's own `.serena/memories` nor
  the primary's (one outside the worktree, one in a sibling directory whose
  name starts with this worktree's name, or one elsewhere inside this
  worktree), or the worktree's whole `.serena` is a symlink to a directory
  outside the worktree
- When the script runs from the worktree
- Then `ext.md` stays where it is, the primary gains no `ext.md`, stderr has
  `resolves to <resolved-abs>, which is not the memories directory of
  worktree <worktree-abs>; 1 memories left in place, not relocated`, and
  both backends are written
- Given the primary's `.serena/memories` is a symlink to a missing directory
  and the worktree holds `s.md`, in its own directory or in one linked from
  outside the worktree
- When the script runs from the worktree
- Then it exits 1, stderr names the missing target and ends with `no backend
  was written.`, `s.md` stays where it was, the symlink stays, and no
  backend is called
- Given the primary's `.serena/memories` is a symlink to a missing directory
  and the worktree's `.serena/memories` holds no `*.md` file
- When the script runs from the worktree
- Then it exits 0, both backends are written, and the symlink stays
- Given the primary's `.serena/memories` is a regular file, or is absent
  while its `.serena` directory is not writable, and the worktree holds
  `s.md`
- When the script runs from the worktree
- Then it exits 1, stderr has `exists and is not a directory` or `could not
  create` with the path, ends with `no backend was written.`, `s.md` stays
  in the worktree, and no backend is called

#### §S5 serena-project-resolution

**EARS**: The system shall pass the Serena project to the CLI as an
absolute path: `serena=<abs-dir>` when given and it contains
`.serena/project.yml`, else the primary checkout, else no project argument
(outside git the Serena CLI's own default applies). If `serena=` names a
directory without `.serena/project.yml` the system shall exit 1 before any
backend call. When `serena=` is not given and `$PWD` is itself a Serena
project different from the chosen one, the system shall print a divergence
warning naming both paths.

**GWT**:
- Given `serena=$D` where `$D/.serena/project.yml` is missing
- When the script runs
- Then exit 1, stderr `Error: serena=$D is not a Serena project`, and no
  `serena_read.argv` or `bm_read.argv` exists
- Given `$PWD/.serena/project.yml` exists and the primary checkout is a
  different directory
- When the script runs without `serena=`
- Then stderr contains `Warning: cwd <PWD> is itself a Serena project; this
  checkpoint is written to <primary> ... pass serena=<PWD>`

#### §S6 reload-block-absolute-locations

**EARS**: The system shall end stdout with a Reload block listing the
Serena memory file's absolute path, the Basic-Memory permalink with
project and folder, the plan path when set, the worktree line when in a
worktree, the relocation counts when any, and the reload flag path when
written; `report_success` on stderr shall name the same Serena path and
project.

**GWT**:
- Given a successful run from a worktree with `primaryProject smith`
- When the script finishes
- Then stdout contains lines `- Serena: <primary>/.serena/memories/<label>.md`,
  `- Basic-Memory: <permalink> (project: smith, folder: <folder>)`,
  `- Worktree: <abs> (branch <b>) — resume with EnterWorktree path=<abs>`,
  `- Reload flag: <path>`

#### §S7 write-order-invariant

**EARS**: The system shall perform argument validation, project
resolution, and worktree-memory relocation before the first backend
call; a failure before that call shall leave both backends untouched. A
failed write of one backend is covered by §parallel-rollback.

**GWT**:
- Given any exit-1 condition in §S2, §S4, §S5
- When the script exits
- Then no `serena_read.argv`, `serena.argv`, `bm_read.argv`, or `bm.argv`
  exists (existing `write-checkpoint.test.sh:141-143` invariant retained)

#### §S8 test-isolation

**EARS**: The test suite shall export `CLAUDE_CONFIG_DIR` to a temporary
directory before the first test and shall assert at its end that no
`.pending-memory-restore-*` file under `$HOME/.claude/plans` records a
working directory of this suite run, and that at least one of the suite's
own flags does record one.

**GWT**:
- Given any number of flag files in `$HOME/.claude/plans`, changing or not
  during the run
- When the whole suite runs
- Then none of them names the suite's temporary directory, the temporary
  `CLAUDE_CONFIG_DIR` holds at least one flag, and at least one flag there
  names it

#### §S9 no-client-identifiers

**EARS**: The system (script, tests, SKILL.md, references) shall contain
no client, company, ticket, or client-folder identifier as defined by the
local leak guard's denylist (Basic-Memory project names are not in it); the local leak
guard (`smith-secret-guard-local`) is the check.

**GWT**:
- Given the staged diff of this change
- When the pre-commit and commit-msg hooks run
- Then both pass

## 2026-12-20: correction of the relocation of an identical copy

§S4 said that the worktree copy of a byte-identical memory is removed (`rm`). The script moves it aside into a new temporary folder (`move_to_temp` in `smith-checkpoint/scripts/write-checkpoint.sh`), as `§moved-aside-wording` above requires; §S4 now says so, and its two "remove" clauses say "set aside".
