# Plan: smith-axiom-objective

Source: `intent.md` and `spec.md` in this folder.

## Files that change

- `smith-axiom-objective/SKILL.md` (new): OB-2 to OB-5, OB-10, OB-11.
- `AGENTS.md`: the "Always loaded" line (OB-1).
- `README.md`: the Core row (OB-9).
- `smith-ctx-claude/REFERENCE.md`: the skill list and the description list (OB-9).
- `smith-review/SKILL.md`: the pointer notice, step 0 and step 5 (OB-6, OB-7).
- `smith-sdlc/SKILL.md` and `smith-sdlc/references/PLAYBOOK.md`: the mapping and the extra `plan.md` heading (OB-8).
- `docs/smith-axiom-objective/`, `docs/smith-review/` and `docs/smith-sdlc/`: these documents and ADRs.

Places searched and left unchanged, each with its reason:

- `.github/workflows/ci.yml`, `smith-preflight/SKILL.md`, `smith-preflight/scripts/anchor-signatures.sh`, `tools/test/hidden-reads.json`: they run or name `verify-anchors.sh`, which finds anchored `smith-axiom-*` skills by itself.
- `tests/smith-axiom-identifier/`, `tests/smith-preflight/`: fixtures of that script, with their own demo skills.
- `smith-guidance/`, `smith-standards/` (`SKILL.md` and the two `locator-pointer.test.sh`): they point to the locator anchor of `smith-axiom-identifier` only.
- `smith-skills/SKILL.md`: it states the pointer rule for the family, not a member list.
- `smith-ctx-claude/skill-gate.json` (`alwaysLoaded`): it lists four skills and omits `smith-axiom-identifier` and `smith-removal`, which were added without it; no rule of the table names the new member.

## Order of work

1. `docs(smith-axiom-objective): add intent, spec, plan and ADRs`.
2. `feat(smith-axiom-objective): add member, map it in review and sdlc`: the skill, its registration, `smith-review` and `smith-sdlc` in one commit, because the pointers need the anchors in the same tree.

## Risks

- `smith-review/SKILL.md` and `smith-sdlc/SKILL.md` grow: each pointer carries a 64-character hash.
- The overlap with the "Report done only after verification" lines of `smith-guidance` stays until a later change.
- Any edit of a section of the member changes its hash and breaks its pointers until they are updated; `verify-anchors.sh` catches that.
- The pull request that removes the skill router (#506) edits the same line of `AGENTS.md`; the second to merge rebases.

## Proof

- The case "an anchored smith-axiom-* skill missing from the Always loaded line fails" of `tests/smith-axiom-identifier/scripts/verify-anchors.sh` shows that removing the member from the "Always loaded" line fails the check.
- `sh smith-axiom-identifier/scripts/verify-anchors.sh` prints `verify-anchors: 9 anchors and 7 pointers checked, 0 problems`; at `origin/main` it checks 7 anchors and 4 pointers.
- `git grep -c "@smith-axiom-objective/SKILL.md#" -- smith-review/SKILL.md` prints `2`.
- `git grep -n "smith-axiom-objective" -- AGENTS.md README.md smith-ctx-claude/REFERENCE.md` prints the four registration lines.
- `uv run --with tiktoken` counts `smith-axiom-objective/SKILL.md` below 2000 `cl100k_base` tokens.
- `git grep -n -i -e "definition of done" -e "acceptance criteri" -e scrum -e "a change" -e "the change" -e "commit type" -e "stated goal" -e finding -- smith-axiom-objective/SKILL.md` and `git grep -n "part of" -- smith-axiom-objective/SKILL.md` print nothing.
- `git grep -n "Only the user may change" -- smith-axiom-objective/SKILL.md` prints the last bullet of the section, and `git grep -n "for its own criteria only" -- smith-review/SKILL.md` prints the Required label (OB-11).
- `git diff origin/main -- smith-review/SKILL.md` touches only the notice line, the opening of step 0 and the opening and last sentences of step 5.
- `git grep -n "Definition of done" -- smith-sdlc` prints the template sentence and the PLAYBOOK note.
- `sh tools/test/run.sh --all` ends with all tests passing.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-13: Proof for a default round limit

- `git grep -n "it is three" -- smith-axiom-objective/SKILL.md` prints one
  line, the last bullet of "Stopping Rule" (OB-12).
- `git grep -n "stopping-rule-v0.1.0" -- "smith-*/SKILL.md"` prints nothing, and
  `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.
- `uv run --with tiktoken` counts `smith-axiom-objective/SKILL.md` below
  2000 `cl100k_base` tokens (OB-10).
