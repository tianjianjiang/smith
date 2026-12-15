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
7. `tools/test/run.sh --all` ends with no failure.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-15: AGENTS.md keeps only what every harness needs

The definition of done above applies unchanged.

### Files that change

- `AGENTS.md`: delete "Claude Code Skills Integration", "Checkpoint & Reload
  Prerequisites", "Guard Hooks", "Available Skills" and "Platform
  Compatibility"; reduce "Serena MCP Integration" to one pointer; delete the
  Skill-tool paragraph of "Skill Loading".
- `smith-ctx-claude/REFERENCE.md`: "Skills Directory Integration" gains four
  short paragraphs (invoking a skill, instruction files, guard hooks,
  checkpoint prerequisites). The symlink and the `smith-` prefix reason are
  already in that section, and the catalog is already in the same file.
- `docs/AGENTS.md/`: this section of the three documents and two ADRs.

### Order of work

1. `docs(AGENTS.md): add intent, spec, plan and ADRs for shared-only content`.
2. `refactor(AGENTS.md): move Claude Code-only sections out`: the change;
   Proof commands 1 to 8 are run at `origin/main` first and show the old
   text.

### Risks

- A reader of `AGENTS.md` under Claude Code no longer sees the Skill-tool
  sentence at session start. The `skill-read-substitution-guard` hook
  advises the same rule on a `Read` of a `SKILL.md`; the sentence stays in
  `REFERENCE.md`, read on demand.
- Behaviour evals. A change to `AGENTS.md` is not a change of a `SKILL.md`
  (`smith-skills` "Quality Assurance for a Skill Change"), and no
  `SKILL.md` or description changes, so no case is required by that rule. By
  block moved: the Skill-tool sentence is the only one that can change what
  an agent does; a case would need a session with and without `AGENTS.md`
  loaded, costs money and is not run without a yes. The checkpoint
  prerequisites, the guard hooks and the symlink are already in their owning
  skills; the guards act mechanically; the Serena pointer leaves the
  `smith-serena` description unchanged.

### Proof

Run in the repository root; "at `origin/main`" means the same command with
`git show origin/main:AGENTS.md` or `git show origin/main:smith-ctx-claude/REFERENCE.md`
as input.

1. `grep -n -E '^## (Claude Code Skills Integration|Checkpoint & Reload Prerequisites|Guard Hooks|Available Skills|Platform Compatibility)$' AGENTS.md`
   prints nothing (at `origin/main`: five lines).
2. `grep -n 'invoke the skill via the Skill tool' AGENTS.md smith-ctx-claude/REFERENCE.md`
   prints one line, of `REFERENCE.md` (at `origin/main`: one line, of
   `AGENTS.md`).
3. `sed -n '/^## Serena MCP Integration/,/^## Core Principles/p' AGENTS.md | grep -v -E '^(## |$)'`
   prints ``See `@smith-serena/SKILL.md`.`` only.
4. `sed -n '/^## Skills Directory Integration/,/^## Claude Code Features/p' smith-ctx-claude/REFERENCE.md | grep -c 'auto-loads'`
   prints `0`; the same input with `grep -o -E '@smith-(skills|git|worktree|checkpoint)/SKILL.md'`
   prints four lines.
5. `git diff -U0 origin/main -- AGENTS.md | grep -E '^[-+].*(skill-router|Always loaded|Token budget)'`
   prints nothing.
6. `grep -o -E '@[a-z0-9-]+/[A-Za-z0-9_./-]*' AGENTS.md | sort -u | while read p; do [ -e "${p#@}" ] || echo MISSING $p; done`
   prints nothing.
7. `grep -o -E '@smith-[a-z-]+/SKILL.md' smith-ctx-claude/REFERENCE.md | sort -u | while read p; do [ -e "${p#@}" ] || echo MISSING $p; done; [ -e README.md ] || echo MISSING README.md`
   prints nothing.
8. `git diff origin/main --stat -- smith-ctx-claude ':!smith-ctx-claude/REFERENCE.md'`
   prints nothing.
9. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0 and
   `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
   prints `anchor-signatures PASS`.
10. `sh tools/test/run-affected.sh origin/main` ends with no failure.
