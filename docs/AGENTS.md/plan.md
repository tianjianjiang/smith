# Plan: AGENTS.md with one context threshold pair (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `AGENTS.md`: remove "Platform Context (Load First)" and "Kiro Terminal";
  rewrite the two lines of "Proactive Context Management"; drop Kiro,
  Cursor and the `.mdc` note from "Platform Compatibility".
- `smith-ctx/SKILL.md`: the "Context lifecycle" line states the pair; the
  "Platform Reference" line loses its percentages.
- `smith-skills/SKILL.md`: the threshold line under "Rule Loading
  Notification" and the reference-data example state the pair without
  platform names.
- `docs/AGENTS.md/`: these documents and two ADRs.

## Order of work

1. `docs(AGENTS.md): add intent, spec, plan and ADRs for one threshold pair`.
2. `refactor(AGENTS.md): state one context threshold pair`: the change; the
   Proof commands are run at `origin/main` first and show the old text.

## Risks

- Cursor and Kiro users lose the terminal limits of "Kiro Terminal"; the
  decision is recorded in the ADR.
- `docs/smith-ctx/spec.md` §suggestion-format requires "Platform
  Reference" to keep the reset action line; the line stays and only its
  percentages move.

## Proof

Run in the repository root. Each command shows the old text at `origin/main`
(`git grep ... origin/main -- «path»`) and the expected output on the
branch.

1. `git grep -n -i -E 'Platform Context|Kiro|Cursor' -- AGENTS.md` prints
   nothing.
2. `git grep -n -F 'Warning 50%, Critical 60%' -- AGENTS.md` prints one
   line; `git grep -n 'platform skill' -- AGENTS.md` prints nothing.
3. `git grep -n -E '(Warning|Critical) [0-9]+%' -- smith-ctx/SKILL.md`
   prints one line, the "Context lifecycle" line, with 50% and 60%.
4. `git grep -n -E '70%|80%|Cursor|Kiro' -- smith-skills/SKILL.md` prints
   nothing; `git grep -n -i 'threshold' -- smith-skills/SKILL.md` prints
   lines with no platform name.
5. `git diff origin/main --stat -- smith-ctx-claude` prints nothing.
6. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0 and
   `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
   prints `anchor-signatures PASS`.
7. `smith-ctx-claude/scripts/tests/run.sh --all` and the `smith-skills`
   run-all script end with no failure.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
