# Plan: smith-ctx wording of reset, scan and handoff (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-ctx/SKILL.md`, six lines:
  1. the "Agent RECOMMENDS" line becomes the line that only the user
     executes a reset;
  2. the first step of "Loading order";
  3. the label "Always preserve";
  4. the label "Always discard";
  5. its first item;
  6. the suggestion template.
- `docs/smith-ctx/`: these documents. No ADR: the change takes no decision
  that outlives it; the threshold pair is left to other changes (see
  `intent.md`).

## Order of work

1. `docs(smith-ctx): add intent, spec and plan for reset wording`.
2. `docs(smith-ctx): reword reset, scan, handoff and suggestion`: the
   wording; the Proof commands are run at `origin/main` first and show the
   old text.

## Risks

- The "Agent role" line and the closing checklist of `smith-ctx/SKILL.md`
  still say "Recommend"; the file reads uneven until the changes that own
  those lines land.
- No test pins the wording; the Proof commands below are run by hand.

## Proof

Run in the repository root. Each command shows the old text at `origin/main`
(`git grep ... origin/main -- smith-ctx/SKILL.md`) and the expected output
below on the branch.

1. `git grep -n -F '**Only the user executes a context reset**; a reply that suggests one lists what the handoff keeps.' -- smith-ctx/SKILL.md`
   prints one line; `git grep -n 'Agent RECOMMENDS' -- smith-ctx/SKILL.md`
   prints nothing.
2. `git grep -n -F '1. **Metadata scan**: search file names and contents for locations before reading files' -- smith-ctx/SKILL.md`
   prints one line; `git grep -n 'Glob/Grep' -- smith-ctx/SKILL.md` prints
   nothing.
3. `git grep -n -E '^\*\*A handoff summary written before a context reset (contains|omits):\*\*$|^- Raw tool output$' -- smith-ctx/SKILL.md`
   prints three lines; `git grep -n -E 'Always preserve|Always discard|Verbose tool outputs' -- smith-ctx/SKILL.md`
   prints nothing.
4. `git grep -n -A3 -F '**Suggestion format:**' -- smith-ctx/SKILL.md`
   prints the label, the opening fence and the two template lines;
   `git grep -n 'platform skill' -- smith-ctx/SKILL.md` prints nothing.
5. `git grep -n -F 'Action: `/clear`' -- smith-ctx/SKILL.md` prints one
   line (the reset action of Claude Code in "Platform Reference").
6. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0 and
   `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
   prints `anchor-signatures PASS` (in a worktree the variable is needed).

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-07: erase rules that other skills or the text itself cover

### Files that change

- `smith-ctx/SKILL.md`: the "Agent role" line, two "Rules" bullets, the
  "Serena MCP Preference" section, the "Reference format" line, the "Ralph
  Loop Context Management" section and one "Related" link.
- `smith-guidance/references/IN-BAND-PROGRESS.md`: one list item, the rest
  renumbered.
- `docs/smith-ctx/`: these documents. No ADR: the erasures take no decision
  that outlives them.

### Order of work

1. `docs(smith-ctx): add intent, spec and plan for erased rules`.
2. `docs(smith-ctx): erase rules other skills or the text cover`: the
   erasures; the Proof commands are run at `origin/main` first and show the
   old text.

### Risks

- Another skill may name a removed section. The Proof search of command 6
  finds such references.
- No test pins the wording; the Proof commands are run by hand.

### Proof

Run in the repository root.

1. `git grep -n 'Agent role' -- smith-ctx/SKILL.md` prints nothing.
2. `git grep -n -E 'Filter with Grep|Load targeted sections' -- smith-ctx/SKILL.md`
   prints nothing; `git grep -n -c 'Reuse context from files already read' -- smith-ctx/SKILL.md`
   prints `smith-ctx/SKILL.md:1`.
3. `git grep -n -E 'Serena MCP Preference|Context savings' -- smith-ctx/SKILL.md`
   prints nothing; `git grep -n -F 'Tool Preference Order' -- smith-serena/SKILL.md`
   prints one line.
4. `git grep -n -E 'Reference format|Ralph Loop Context|@smith-ctx-claude/SKILL.md' -- smith-ctx/SKILL.md`
   prints nothing.
5. `grep -n -E '^[0-9]\. ' smith-guidance/references/IN-BAND-PROGRESS.md`
   prints three lines numbered 1, 2 and 3; `git grep -n 'never point at tool output' -- smith-guidance/references/IN-BAND-PROGRESS.md`
   prints nothing.
6. `git grep -n -E 'smith-ctx.*(Serena MCP Preference|Ralph Loop Context)' -- . ':!docs'`
   prints nothing.
7. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0 and
   `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
   prints `anchor-signatures PASS`.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
