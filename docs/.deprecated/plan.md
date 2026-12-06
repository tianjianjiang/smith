# Plan: retire smith-ctx-cursor and smith-ctx-kiro (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `git mv smith-ctx-cursor .deprecated/smith-ctx-cursor` and
  `git mv smith-ctx-kiro .deprecated/smith-ctx-kiro`.
- `git mv smith-ctx-claude/evals/skill-trigger/smith-ctx-cursor.json .deprecated/smith-ctx-cursor/skill-trigger.json`,
  and the same for `smith-ctx-kiro`.
- `.deprecated/README.md`: new, one row per retired skill.
- `AGENTS.md`: the two platform-detection steps that load the retired skills
  are removed, the list is renumbered, and the default step no longer names
  Cursor.
- `README.md`: the two names leave the "Context" row.
- `smith-ctx/SKILL.md`: the Kiro and Cursor rows of "Platform Reference", the
  two "Related" lines, and the clause of "Serena MCP Preference" that points to
  `smith-ctx-kiro`.
- `smith-ctx-claude/REFERENCE.md`: the two skill entries of the platform list
  and the two description entries.
- `smith-serena/SKILL.md`: the "Related" line for `smith-ctx-kiro`.
- `smith-tools/SKILL.md`: the line "For MCP server configuration in Kiro".
- `docs/.deprecated/`: these documents.
- Left alone: `smith-ctx-claude/SKILL.md`, `smith-settings`,
  `smith-ctx-claude/skill-triggers.json` and its test name neither skill at
  `origin/main`; the dated records listed in `intent.md`.

## Order of work

1. `docs(.deprecated): add intent, spec, plan, ADRs for retirement`.
2. `refactor(.deprecated): retire smith-ctx-cursor and smith-ctx-kiro`: the
   moves, the README and the pointer removals; the Proof commands are run at
   `origin/main` first and show the old state.

## Risks

- A test or script that enumerates skill folders or eval files fails once the
  folders move; the runners of Proof command 6 catch it.
- A live pointer to a retired skill that Proof command 3 misses because it
  names the skill without the `smith-ctx-` prefix.
- `smith-ctx-claude-mode-auto` stays live; it is out of scope.

## Proof

Run in the repository root. Commands 1 to 5 show the old state at
`origin/main` (replace `--` paths by `origin/main`).

1. `ls -d smith-ctx-cursor smith-ctx-kiro` prints "No such file" twice;
   `ls .deprecated/smith-ctx-cursor/SKILL.md .deprecated/smith-ctx-kiro/SKILL.md`
   prints both; `git diff -M --stat origin/main | grep '=>'` shows the renames.
2. `grep -c -E '^\| `smith-ctx-(cursor|kiro)`' .deprecated/README.md` prints 2.
3. `git grep -l -E 'smith-ctx-(cursor|kiro)' -- . ':!docs' ':!smith-ctx-claude/references' ':!.deprecated'`
   prints nothing.
4. `git grep -n -E '^- \*\*(Kiro|Cursor)\*\*' -- smith-ctx/SKILL.md` prints
   nothing and `git grep -n -F '**Claude Code**' -- smith-ctx/SKILL.md` prints
   a line; `git grep -n -i -E 'kiro\*|ctx-cursor' -- AGENTS.md` prints nothing.
5. `ls smith-ctx-claude/evals/skill-trigger | grep -E 'ctx-(cursor|kiro)'`
   prints nothing; `ls .deprecated/*/skill-trigger.json` prints two files.
6. `sh smith-ctx-claude/scripts/tests/run.sh --all`,
   `sh smith-skills/scripts/tests/run-all.sh` and
   `sh smith-serena/scripts/tests/run-all.sh` end with no failure;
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
