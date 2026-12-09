# Spec: skill-router reliance

## SR-1

When `AGENTS.md` describes how skills trigger, the system shall name the
frontmatter `description` as the trigger and shall not present the
`skill-router` hook or `skill-triggers.json` as a safety net.

- Given `AGENTS.md` at the repository root
- When it is searched for `safety net` near `skill-router`
- Then nothing is found, and the "Skill Loading" section says the router is
  not relied on to trigger a skill

Carried by the first Proof command in `plan.md`.

## SR-2

The system shall leave the router hook and its table in place.

- Given `smith-ctx-claude/scripts/skill-router.mjs` and
  `smith-ctx-claude/skill-triggers.json`
- When the change is applied
- Then both files exist and `tests/smith-ctx-claude/scripts/skill-router.sh`
  still passes

Carried by the second and third Proof commands in `plan.md`.

## 2026-12-09: removal of the router

SR-2 no longer holds; SR-3 replaces it. SR-1 holds, and SR-5 and SR-6 extend it.

## SR-3

The system shall hold no skill-router script, no trigger table and no test of
them.

- Given the repository after the change
- When `git ls-files` is asked for `smith-ctx-claude/scripts/skill-router.mjs`,
  `smith-ctx-claude/skill-triggers.json` and
  `tests/smith-ctx-claude/scripts/skill-router.sh`
- Then it lists none of them

Carried by the first Proof command of the 2026-12-09 section of `plan.md`.

## SR-4

When the names `skill-router` or `skill-triggers` are searched in the tracked
files, the system shall find them only in the removal records and in merged
documents of earlier changes.

- Given the repository after the change
- When `git grep -i -E "skill-router|skill-triggers"` runs
- Then every hit is in a file listed under "Remaining hits" in `plan.md`

Carried by the second Proof command.

## SR-5

The system shall have no trigger table in `smith-ctx-claude/REFERENCE.md` and no
text that tells a skill to register a trigger in a table.

- Given `smith-ctx-claude/REFERENCE.md`, `AGENTS.md` and the plans that named
  the table
- When they are searched for "Trigger Table", "router" and "skill-triggers"
- Then nothing is found, and "Skill Loading" in `AGENTS.md` names the
  `description` as the only trigger

Carried by the third Proof command.

## SR-6

The hook documentation `smith-ctx-claude/references/HOOKS.md` and `README.md`
shall list no router hook, no registration entry for it and no verification
step for it.

- Given the two files
- When they are searched for `skill-router`
- Then nothing is found, and the verification list is numbered without a gap

Carried by the fourth Proof command.

## SR-7

The skill-trigger evaluation shall remain.

- Given `smith-ctx-claude/scripts/skill-trigger-eval.mjs` and
  the `skill-trigger.json` files under `evals/`
- When the change is applied
- Then both are tracked, and
  `tests/smith-ctx-claude/scripts/skill-trigger-eval.sh` passes

Carried by the fifth Proof command.

## SR-8

When the test runner lists or runs all tests, the system shall not list the
router test, and every test shall pass.

- Given the repository after the change
- When `tools/test/run.sh --list` and `tools/test/run.sh --all` run
- Then the list has no router test and the run ends without a failure

Carried by the sixth Proof command.
