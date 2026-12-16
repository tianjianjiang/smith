# Checkpoint citations of Basic-Memory — Spec (the contract)

> The why is in `intent.md`, the decision in `adr/`, the order of work in
> `plan.md`. The test is
> the Proof commands of `plan.md` (the test that once carried them out is
> gone, "2026-12-16" below); the documents are in
> `smith-checkpoint/references/checkpoint-state-integrity/`.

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
