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
- Then both files exist and `smith-ctx-claude/scripts/tests/skill-router.test.sh`
  still passes

Carried by the second and third Proof commands in `plan.md`.
