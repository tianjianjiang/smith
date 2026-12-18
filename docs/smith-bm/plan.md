# Plan: Basic-Memory has its own skill (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-bm/SKILL.md`: new.
- `smith-checkpoint/SKILL.md`: the Basic-Memory facts leave, pointers come.
- `smith-serena/SKILL.md`: the Basic-Memory bullet becomes a pointer.
- `smith-ctx-claude/REFERENCE.md`, `README.md`: the new skill.
- `evals/smith-bm/SKILL.md/skill-trigger.json`: new;
  `evals/smith-checkpoint/SKILL.md/eval.yaml` and `cases/`: one behaviour
  case, written and not run.
- `docs/smith-bm/`, `docs/smith-checkpoint/`, `docs/smith-serena/`: these
  documents, the locators of Q5 and the cite-wrong-locators decision record.

## Order of work

1. Documents, one commit.
2. Behaviour case and trigger eval, before the skill text.
3. `smith-bm/SKILL.md`, then the two skills that point to it, then the
   catalog and the README.

## Risks

- A fact stated in both `smith-bm` and `smith-checkpoint` drifts: Proof 3.
- A later Basic-Memory release moves the cited lines: the locators name a
  commit, so they stay true for 1.1.0 and are re-checked on an upgrade.

## Proof

Run in the repository root.

1. `git grep -c -e 'Can.t locate revision' -e 'Project not found' -e 'bm project move' -e 'bm reindex --full' -e BASIC_MEMORY_MCP_PROJECT -e NOT_FOUND -- smith-bm/SKILL.md`
   prints a count of at least 6 (BM-1).
2. `git grep -o -h 'basic-memory/blob/[0-9a-f]*' -- smith-bm/SKILL.md | sort -u`
   prints one line holding 40 hex digits, and
   `git grep -n -E '[0-9]{4}-[0-9]{2}-[0-9]{2}' -- smith-bm/SKILL.md` prints
   nothing (BM-2).
3. `git grep -n -e "Can't locate revision" -e 'uv tool install' -e 'typically gitignored' -e default_project -- smith-checkpoint/SKILL.md`
   prints nothing, and
   `git grep -c '@smith-bm/SKILL.md' -- smith-checkpoint/SKILL.md` prints a
   count of at least 1 (BM-3).
4. `git grep -n -i -e claude -e 'pi ' -e orca -- smith-bm/SKILL.md` prints
   nothing (BM-4).
5. `git grep -n 'Basic-Memory' -- smith-serena/SKILL.md` prints the one line
   with `@smith-bm/SKILL.md` (BM-5).
6. `git grep -l smith-bm -- smith-ctx-claude/REFERENCE.md README.md evals/smith-bm`
   prints the three files (BM-6).
7. `sh smith-axiom-identifier/scripts/verify-anchors.sh` prints no problem.

## Definition of done

Checked for every change of this repository: the quality gates of
`smith-dev`, a `smith-preflight` GO, and a converged `smith-review` with its
receipt (`smith-review/SKILL.md`).
