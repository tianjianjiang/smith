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

Units 2 to 4 are added to this plan when their units are built.

## Order of work

1. `docs(smith-removal): add intent, spec, plan, ADRs`.
2. `refactor(smith-removal): rename smith-undoable to smith-removal`: the move,
   the description and the references; Proof commands 1 to 4 are run at
   `origin/main` first and show the old state.

## Risks

- A test or trigger file that names the folder fails after the move; the
  runners of Proof command 5 catch it.
- The description describes rules that arrive in unit 2; until then it is
  wider than the file.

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
5. `sh smith-ctx-claude/scripts/tests/run.sh --all` and
   `sh smith-skills/scripts/tests/run-all.sh` end with no failure;
   `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0;
   `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
   prints `anchor-signatures PASS`.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
