# Intent: the checkpoint documents cite Basic-Memory by what is true

## Problem

The checkpoint state integrity spec and plan
(`smith-checkpoint/references/checkpoint-state-integrity/`) explain a
failure of `--project <name>` on an unknown name by pointing at
`project_service.py:526` of Basic-Memory 0.22.1. That line is the
"not found in configuration" check inside `move_project`, a path a
`--project` flag never reaches, so the cited reason is wrong. The plan also
lists a `read-note` call that `write-checkpoint.sh` no longer makes, at
script line numbers that no longer match.

## Proposed outcome

- The spec and the plan name the code that raises the error for an unknown
  `--project` name, and the message a reader sees.
- The plan lists only the Basic-Memory calls the script makes, by name.
- Each remaining line-number locator into Basic-Memory 0.22.1 is either
  confirmed against that release or replaced by a name.
- A test fails when a document again cites the wrong line, a call the
  script does not make, or a function the script lacks.

## Affected users and systems

- Readers of the checkpoint spec and plan who follow a citation.
- `smith-checkpoint/scripts/tests/`.

## Constraints

- Only citations change; no requirement, step or script behaviour changes.
- A claim about Basic-Memory holds for the release the document names.

## Open questions

None.

## Out of scope

- The rename of `write_to_basic_memory` to `write_and_verify_basic_memory`:
  already done. No document under `smith-checkpoint/` or `docs/` names the
  old function, and `smith-checkpoint/scripts/write-checkpoint.sh` defines
  the new one.
- A move of the Basic-Memory target for the unknown-name error to
  `api/v2/routers/project_router.py` lines 365-378: in 0.22.1 those lines
  are `get_project_by_id`, which answers an external id and not a name. The
  name is raised in `resolve_project_identifier` of the same file.
- Line-number locators that hold in 0.22.1 (see the spec).

## 2026-12-09: loop pointers

The audit rounds of `smith-checkpoint/SKILL.md` item 5 point to the
objective anchors. The intent is in
[`docs/smith-tests/intent.md`](../smith-tests/intent.md) under the same date.
