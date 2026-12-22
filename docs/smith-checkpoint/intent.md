# Intent: the checkpoint documents cite Basic-Memory by what is true

## Problem

The checkpoint state integrity spec and plan
(`docs/smith-checkpoint/scripts/write-checkpoint.sh/`) explain a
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

## 2026-12-22: scripts and evidence live in a durable path

### Problem

A cleanup or any other task that spans sessions relies on scripts it wrote
and on sources it cites. When those sit in a temporary folder, the system
removes them without warning, and the next session finds a checkpoint that
cites files that no longer exist. `smith-checkpoint/SKILL.md` says nothing
about where such files live or that the checkpoint records their path.
"Checkpoint hygiene" in `smith-validation/SKILL.md` asks for an inventory of
files created outside the repository and, for each, a recorded path or a
move to a durable place, which is the same duty in a skill that a checkpoint
writer does not read for it. The fact that a Basic-Memory folder keeps the
bytes of a copied source only with a `.txt` suffix is stated in no skill.

### Proposed outcome

- `smith-checkpoint/SKILL.md` states that a file a later session needs, such
  as a script or a cited source, moves to a durable path in the turn it is
  written or cited, that the body lists each path with the SHA-256 of a cited
  source, and that only a file no memory needs may stay in a temp folder.
- "Checkpoint hygiene" in `smith-validation/SKILL.md` points to that section
  for what a later session needs and keeps the rest: the census of every file
  created outside the repository, the rule that "persisted to X" needs a
  quoted listing, and the known gap.
- `smith-bm/SKILL.md` states the `.txt` suffix fact, with its source in
  Basic-Memory 1.1.0.
- Each rule is stated once.

### Affected users and systems

- Sessions that resume work from a checkpoint.
- `smith-checkpoint/SKILL.md` (a new section), `smith-validation/SKILL.md`
  (one bullet), `smith-bm/SKILL.md` (one bullet).

### Constraints

- The edit stays out of the Next guidance of `smith-checkpoint/SKILL.md`,
  where another change adds a pointer.
- The wording follows `smith-skills`: no example in parentheses, no
  personal path, no mention of a local rule file.
- A locator into Basic-Memory is pinned to the commit of release 1.1.0, as
  `smith-bm/SKILL.md` already does.

### Open questions

None.

### Out of scope

- Volatile-file handling in `smith-checkpoint/SKILL.md`: the skill has no
  such handling today (the word does not occur in it); the guards of
  `smith-ctx-claude` and `smith-ctx-pi` only list files written under
  volatile prefixes. The new section is its first statement.
- The guards, and any file outside the repository.
- A behaviour-eval run: the cases are written and not run.

## 2026-12-18: locators of 1.1.0, backend facts in smith-bm

The line locators named above for 0.22.1 moved in Basic-Memory 1.1.0 and
are now commit-pinned URLs checked on 2026-12-18; the intent is in
[`docs/smith-bm/intent.md`](../smith-bm/intent.md) under the same subject.
The Basic-Memory facts of `smith-checkpoint/SKILL.md` moved to `smith-bm`.

## 2026-12-09: loop pointers

The audit rounds of `smith-checkpoint/SKILL.md` item 5 point to the
objective anchors. The intent is in
[`docs/smith-tests/intent.md`](../smith-tests/intent.md) under the same date.

## 2026-09-08: moved from `smith-checkpoint/references/intent.md`

### Intent: Fix smith-checkpoint's over-strict token budget

Author: Mike Tian-Jian Jiang (a.k.a. Chiang, Tien Chien). Status: implemented.

#### Problem

`smith-checkpoint/SKILL.md:27` states a hard-sounding "Target: <400 tokens
per checkpoint body," repeated in Procedure step 4 (`SKILL.md:112-113`).
The only code-level check, `write-checkpoint.sh:95-102`
(`warn_if_body_exceeds_budget`), is a non-blocking stderr warning past 1600
bytes — it never truncates or summarizes; the drafted body is passed
through verbatim (`write-checkpoint.sh:113`). Because the prose is the only
enforcement that actually shapes drafting behavior, the drafting agent
reads "<400 tokens" as a hard ceiling and cuts durable content (decisions,
file:line anchors, follow-ups) to fit it. This contradicts the skill's own
completeness requirement: a checkpoint is "not successful until all three
backend writes succeed" (`SKILL.md:153`), and the skill's stated mission is
to "capture what would otherwise be lost across sessions" (`SKILL.md:10`).

#### Proposed outcome

Reword the budget language so completeness is the explicit, binding
requirement and the token figure is a non-blocking starting aim. No code
behavior changes — the warning already only warns.

#### Affected users and systems

- `smith-checkpoint` skill (`SKILL.md`, `scripts/write-checkpoint.sh`) —
  used by any Claude Code session running `/smith-checkpoint`, invoked
  manually or via the `enforce-clear.sh` stop hook in
  `smith-mode-plan-claude`.
- Every future session's post-`/clear` or post-restart handover quality
  depends on this.

#### Constraints

- Must not regress the existing "durable only" scoping (`SKILL.md:18-23`)
  or "use references, not content duplication" format rules
  (`SKILL.md:33-37`) — only the budget-vs-completeness precedence changes.
- Must not turn the warning into a hard block; the script's job is to warn,
  not enforce.

#### Open questions

None outstanding — resolved via `AskUserQuestion` with Mike: budget
direction is "soft guideline, completeness wins"; SDLC artifacts for this
fix live under `smith-checkpoint/references/` per this repo's
agentskills.io-compliant convention.
