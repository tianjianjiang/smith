# Plan: smith-removal (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

Unit 1 (rename):

- `git mv smith-undoable smith-removal`; its frontmatter `name` and
  `description`.
- Every other file that names `smith-undoable`: Proof command 2 lists them at
  `origin/main` (`smith-guidance/SKILL.md`, `README.md`,
  `smith-ctx-claude/REFERENCE.md`, `smith-ctx-claude/references/HOOKS.md`,
  `smith-ctx-claude/skill-triggers.json`,
  `smith-ctx-claude/scripts/erase-guard.mjs`, and documents under
  `docs/`, except ADRs merged before the change, which keep their text). Their wording is changed only where it names the skill.
- `docs/smith-removal/`: these documents.

Unit 2 (rules moved in):

- `smith-removal/SKILL.md`: new sections "Ask first", "Guards" and
  "Removing code", and a changed scope line. The Trash rule is the one
  `smith-undoable` already held, in "Rule".
- `smith-guidance/SKILL.md` and `smith-principles/SKILL.md` keep their
  copies of the ask-first rule and of Chesterton's fence in this unit:
  `smith-removal` is not yet always loaded, so removing the copies would
  leave the rules out of the loaded context. Unit 3 removes them.

Unit 3 (always loaded):

- `AGENTS.md`: `@smith-removal/SKILL.md` joins the "Always loaded" line.
- `smith-ctx-claude/REFERENCE.md`: the catalog line of `smith-removal` moves
  from the "Workflow" block to the "Core (always load)" block, after
  `smith-axiom-identifier`, with the short form of the description.
- `README.md`: `smith-removal` moves from the "Workflow" row to the "Core" row.
- `smith-guidance/SKILL.md`: the ask-first bullet and the erase pointer
  become one pointer to `@smith-removal/SKILL.md`.
- `smith-principles/SKILL.md`: the fence leaves "Fewest assumptions".
- `smith-git/SKILL.md`: the "Let git hooks run" line goes.

Unit 4 is added to this plan when its unit is built.

## Order of work

Unit 1 (merged): steps 1 and 2 below.

1. `docs(smith-removal): add intent, spec, plan, ADRs`.
2. `refactor(smith-removal): rename smith-undoable to smith-removal`: the move,
   the description and the references; Proof commands 1 to 4 are run at
   `origin/main` first and show the old state.

Unit 2:

3. `docs(smith-removal): specify the moved rules` (spec and plan).
4. `feat(smith-removal): add the ask-first, guard and fence rules`.

5. (unit 3) `docs(smith-removal): specify the always-loaded registration`.
6. (unit 3) `feat(smith-removal): load smith-removal in every session`.

## Risks

- A test or trigger file that names the folder fails after the move; the
  runners of Proof command 5 catch it.
- The description describes rules that arrive in unit 2; until then it is
  wider than the file.
- `smith-git/SKILL.md` already holds "Let git hooks run" (the rule of
  "Guards"); until unit 3 it stands in two skills.
- Until unit 3, the ask-first rule and the fence stand in two skills; a later
  edit of one must change the other in the same pull request.

## Proof

Run in the repository root. Commands 1 to 4 show the old state at
`origin/main`.

1. `ls -d smith-undoable smith-removal` prints "No such file" for the first
   and the folder for the second.
2. `git grep -l smith-undoable -- . ':!docs/smith-removal' ':(exclude,glob)**/adr/*.md'` prints nothing; the four ADRs merged before the change keep the old name.
3. `sed -n 1,4p smith-removal/SKILL.md` prints the name and the recorded
   description.
4. `git grep -n -e smith-removal -e smith-undoable -- smith-guidance/SKILL.md smith-ctx-claude/skill-triggers.json`
   prints `smith-removal` lines only.
5. `sh tools/test/run.sh --all` ends with no failure;
   `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0;
   `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
   prints `anchor-signatures PASS`.

Unit 2, run in the repository root:

6. `git grep -c "Ask before any destructive or hard-to-reverse action" -- smith-removal/SKILL.md smith-guidance/SKILL.md`
   prints 1 for each file.
7. `git grep -n -e "standing" -e "Bash(" -- smith-removal/SKILL.md` prints the
   standing-authorization lines (besides the description and scope lines)
   and no `Bash(` line.
8. `git grep -n -i -e "never bypassed" -e "no-verify" -- smith-removal/SKILL.md`
   prints the two lines of "Guards".
9. `git grep -n -i -e "Chesterton" -- smith-removal/SKILL.md`
   prints the rule, besides the description.
10. `wc -w smith-removal/SKILL.md` prints a count below 1,000.
11. `sed -n '/^## Ask first/,/^## Limits/p' smith-removal/SKILL.md | grep -n '('`
    prints one line, "(Chesterton's fence)": a name, not a list of examples.

Unit 3, run in the repository root:

12. `sed -n 's/^\*\*Always loaded:\*\*//p' AGENTS.md | tr ',' '\n'` prints
    the entries, `@smith-removal/SKILL.md` last;
    `sed -n '/^<!-- Core (always load)/,/^$/p' smith-ctx-claude/REFERENCE.md`
    prints the same skills in the same order;
    `git grep -c '<skill name="smith-removal"' -- smith-ctx-claude/REFERENCE.md`
    prints 1.
13. `git grep -n 'smith-removal' -- README.md` prints one table row, "Core".
14. `git grep -n -e "Ask before any destructive" -e "Chesterton" -e "Let git hooks run" -- smith-guidance/SKILL.md smith-principles/SKILL.md smith-git/SKILL.md`
    prints nothing, and `git grep -c 'smith-removal/SKILL.md' -- smith-guidance/SKILL.md`
    prints 1.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
