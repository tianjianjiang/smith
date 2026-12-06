# Plan: skill-router reliance

## Files that change

- `AGENTS.md`: two passages ("Skill Loading", "Semantic Activation")
- `docs/smith-ctx-claude/scripts/skill-router.mjs/adr/`: one ADR
- `docs/smith-ctx-claude/scripts/skill-router.mjs/`: these documents

## Order of work

1. Documents, one commit.
2. Edit `AGENTS.md`.

## Risks

- `AGENTS.md` is always loaded; wording must stay short.
- `smith-ctx-claude/REFERENCE.md` still holds the trigger table; it is
  untouched and removal is the owner's call (see `intent.md`).

## Proof

- `git grep -n "safety net" AGENTS.md`: no output, exit 1 (SR-1).
- `git ls-files smith-ctx-claude/scripts/skill-router.mjs smith-ctx-claude/skill-triggers.json`:
  lists both files (SR-2).
- `bash smith-ctx-claude/scripts/tests/skill-router.test.sh`: last line
  `PASS: skill-router` (SR-2).

## Definition of done

Whatever `smith-dev`, `smith-preflight` and `smith-review` require of every
change of this repository.
