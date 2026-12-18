# Intent: Basic-Memory has its own skill

## Problem

`smith-checkpoint/SKILL.md` holds Basic-Memory's install, project
resolution, tool and version facts among the steps of the checkpoint script,
and `smith-serena/SKILL.md` holds one bullet about its store. A reader who
uses Basic-Memory outside a checkpoint has no skill to load, and a reader
of the checkpoint skill reads tool facts that are not the checkpoint's.
Locators into Basic-Memory in the checkpoint documents name release 0.22.1,
and its `reindex --full` has since changed meaning.

## Proposed outcome

- A skill `smith-bm` states what Basic-Memory does: install, tools, project
  selection and the `bm` commands the smith documents use, each version
  fact with a commit-pinned locator.
- `smith-checkpoint` states only what its script does with Basic-Memory and
  points to `smith-bm` and `smith-serena` for the tools.
- The locators in the checkpoint documents name release 1.1.0 and the day
  they were checked.

## Affected users and systems

- Agents that read or write Basic-Memory, and those that run
  `/smith-checkpoint`.
- `smith-checkpoint`, `smith-serena`, the catalog of `smith-ctx-claude`,
  `README.md`, `evals/`, `docs/smith-checkpoint/`.

## Constraints

- No step, argument or script behaviour of `/smith-checkpoint` changes.
- Skill text is short and names no harness.
- References and locators follow `smith-axiom-identifier`.

## Open questions

None.

## Out of scope

- A move of the Serena relocation procedure out of `smith-checkpoint`: it is
  the procedure of `write-checkpoint.sh`.
- Old references of `smith-checkpoint` that this change does not touch.
- Running the behaviour case: it is written, not run.
