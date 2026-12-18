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
the line shall be one of Basic-Memory 0.22.1: `project_resolver.py:61-67`
(the environment constraint), `config.py:744-748` (creating `main` when no
project exists), `cli/commands/project.py:991` (`move_project`) and
`cli/commands/db.py:278-286` (`reindex`).

**GWT**:
- Given the source of `basic-memory==0.22.1`
- When a reader opens each file at the named lines
- Then the lines hold the code the document describes (verified by hand
  once, 2026-12-06; the source is not in this repository, so the test does
  not carry it out)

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
