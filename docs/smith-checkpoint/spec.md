# Checkpoint citations of Basic-Memory — Spec (the contract)

> The why is in `intent.md`, the decision in `adr/`, the order of work in
> `plan.md`. The test is
> the Proof commands of `plan.md` (the test that once carried them out is
> gone, "2026-12-16" below); the documents are in
> `docs/smith-checkpoint/scripts/write-checkpoint.sh/`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §unknown-project-citation

**EARS**: Where `spec.md` or `plan.md` explains the failure of `--project
<name>` on a name absent from the configuration, it shall name
`resolve_project_identifier` in `api/v2/routers/project_router.py` and the
message `Project not found: '<name>'`, and shall not cite
`project_service.py:526` or the text `not found in configuration`.

**GWT**:
- Given `spec.md` and `plan.md` of checkpoint-state-integrity
- When the test searches each
- Then each names `resolve_project_identifier`, and neither holds
  `project_service.py:526` or `not found in configuration`

## §calls-the-script-makes

**EARS**: The plan shall name only Basic-Memory commands that
`smith-checkpoint/scripts/write-checkpoint.sh` calls, and shall name the
write function it defines.

**GWT**:
- Given `plan.md` and `write-checkpoint.sh`
- When the test searches both for `read-note`
- Then neither holds it, and the script defines
  `write_and_verify_basic_memory` while neither document names
  `write_to_basic_memory`

## §remaining-line-locators

**EARS**: Where a document keeps a line-number locator into Basic-Memory,
the locator shall be a commit-pinned URL with a line selector into
Basic-Memory 1.1.0 and shall carry the version and the check date:
[project_resolver.py#line=52,59](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/project_resolver.py#line=52,59) (the environment constraint before an explicit project), [config_models.py#line=957,961](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/config_models.py#line=957,961) (creating `main` when no
project exists), [project.py#line=1457,1467](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/cli/commands/project.py#line=1457,1467) (`move` updates only the configured path),
[db.py#line=332,337](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/cli/commands/db.py#line=332,337) and [db.py#line=343,345](https://github.com/basicmachines-co/basic-memory/blob/51036fbadc850dc1686dcb9c22df76885d153201/src/basic_memory/cli/commands/db.py#line=343,345) (`reindex --full`: a full project-index run plus a full
re-embed when semantic search is on; 0.22.1 gave it
`cli/commands/db.py:278-286`).

**GWT**:
- Given the source of `basic-memory==1.1.0`
- When a reader opens each file at the named lines
- Then the lines hold the code the document describes (verified by hand,
  2026-12-18, against the installed 1.1.0, whose files equal the files of
  the pinned commit; the source is not in this repository, so no command
  carries it out)

## 2026-12-22: scripts and evidence live in a durable path

The text is the section "Files a later work thread relies on" of
`smith-checkpoint/SKILL.md`. The scenarios are carried out by the Proof
commands of `plan.md` for this date; `RANGE` there is that section.

### §durable-path

**EARS**: Where a file is needed by a later session, such as a script or a
cited source, the skill shall require it to move to a durable path in the
turn it is written or cited.

**GWT**:
- Given `smith-checkpoint/SKILL.md`
- When `RANGE` is searched
- Then it holds `durable path` and `in the turn it is written or cited`

### §path-recorded

**EARS**: When a checkpoint body is drafted, the skill shall require it to
list each such path under Related, with the SHA-256 of a cited source.

**GWT**:
- Given `RANGE`
- When it is searched
- Then it holds `Related` and `SHA-256`

### §temp-only-unneeded

**EARS**: The skill shall allow a file to stay in a temp folder only when no
memory needs it.

**GWT**:
- Given `RANGE`
- When it is searched
- Then it holds `Only a file that no memory needs may stay in a temp folder`

### §hygiene-points-here

**EARS**: Where "Checkpoint hygiene" of `smith-validation/SKILL.md` concerns
a file a later session needs, it shall point to the section and shall not
state the move to a durable path itself; it shall keep the census, the rule
for a "persisted to X" claim and the known gap.

**GWT**:
- Given the bullet "Checkpoint hygiene" of `smith-validation/SKILL.md`
- When it is read
- Then it names `Files a later work thread relies on`, holds `census`,
  `persisted to` and `Known gap`, and does not hold `move it somewhere
  durable`

### §suffix-in-smith-bm

**EARS**: `smith-bm/SKILL.md` shall state that a source copied into a
project's folder is copied with a `.txt` suffix because Basic-Memory treats
only `.md` and `.markdown` as notes and writes front matter into a note that
lacks it, shall cite the 1.1.0 code that decides it by commit-pinned
locators, and shall say to hash the copy after the write.

**GWT**:
- Given `smith-bm/SKILL.md`
- When it is searched for `.md.txt`
- Then the line holds `.html.txt`, `hash it after the write` and links into
  `runtime/storage.py` and `indexing/batch_indexer.py` at the commit that
  every other locator of the file names (checked 2026-12-23 against the
  installed 1.1.0, whose two files equal the files of that commit)

### §stated-once

**EARS**: The durable-path rule shall appear once in the skills, and
`RANGE` shall not state the Basic-Memory suffix fact.

**GWT**:
- Given all `SKILL.md` files
- When `grep -l 'Files a later work thread relies on'` lists the files that
  define it, and `RANGE` is searched for `.txt`
- Then `smith-checkpoint/SKILL.md` defines it, the other listed files only
  point to it, and `RANGE` holds no `.txt`

## 2026-12-18: locators of 1.1.0, backend facts in smith-bm

§remaining-line-locators above now names Basic-Memory 1.1.0, checked
2026-12-18; the moves are in
[the decision record](adr/2026-12-06-cite-wrong-locators.md). The
Basic-Memory facts of `smith-checkpoint/SKILL.md` moved to `smith-bm`; the
spec is [`docs/smith-bm/spec.md`](../smith-bm/spec.md) BM-3.

## 2026-12-09: loop pointers

The audit rounds of `smith-checkpoint/SKILL.md` item 5 point to the
objective anchors. The spec is in
[`docs/smith-tests/spec.md`](../smith-tests/spec.md) under the same date.

## 2026-12-16: the citations are checked by Proof commands

§unknown-project-citation and §calls-the-script-makes name documents and
one script and run no code of the repository. The test that carried them out
is erased; Proof commands 1 to 3 of `plan.md` for this date carry out the
same scenarios, and "the test" in the scenarios above reads "the command".
§remaining-line-locators was never carried out by a test.

## 2026-09-08: moved from `smith-checkpoint/references/spec.md`

### smith-checkpoint token budget — Spec (the contract)

#### §budget-is-a-guideline

**EARS (Easy Approach to Requirements Syntax)**: While drafting a checkpoint
body, the drafting agent shall treat ~400 tokens as a non-binding starting
aim, not a ceiling.

**GWT (Given-When-Then)**:
- Given a session with more durable content than fits in ~400 tokens
- When the agent drafts the checkpoint body
- Then the agent includes all durable content (decisions, file:line
  anchors, PR/commit references, open follow-ups) even if the body exceeds
  ~400 tokens

#### §completeness-takes-precedence

**EARS**: If capturing all durable content would exceed the token
guideline, the system shall treat completeness as the binding requirement
and the token count as secondary.

**GWT**:
- Given a conflict between hitting the ~400-token aim and including a
  durable fact
- When the agent drafts the body
- Then the durable fact is kept and the token aim is exceeded

#### §warning-stays-non-blocking

**EARS**: When a checkpoint body exceeds ~1600 bytes, the system shall
print an informational stderr message and shall not truncate, summarize,
or block the write.

**GWT**:
- Given a checkpoint body over 1600 bytes
- When `write-checkpoint.sh` runs `warn_if_body_exceeds_budget`
- Then a stderr note is printed and the full body is still written to both
  backends unmodified

#### §durable-scoping-unchanged

**EARS**: The system shall continue to exclude transient chatter and
repo/git-recorded facts from the checkpoint body, unaffected by this
change.

**GWT**:
- Given the existing "Durable only" and "Use references, not content
  duplication" rules (`SKILL.md:18-23`, `SKILL.md:33-37`)
- When this fix is applied
- Then those rules remain textually unchanged and still govern what
  counts as checkpoint content
