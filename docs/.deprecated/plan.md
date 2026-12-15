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
6. `sh tools/test/run.sh --all`,
   `sh tools/test/run.sh --all` and
   `sh tools/test/run.sh --all` end with no failure;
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

# 2026-12-07: Retire smith-ctx-claude-mode-auto

## Files that change

- `git mv smith-ctx-claude-mode-auto .deprecated/smith-ctx-claude-mode-auto` and
  `git mv smith-ctx-claude/evals/skill-trigger/smith-ctx-claude-mode-auto.json .deprecated/smith-ctx-claude-mode-auto/skill-trigger.json`.
- `.deprecated/README.md`: one row.
- `README.md`: the name leaves the "Other" row.
- `smith-ctx-claude/SKILL.md`: the "Related" line becomes the URL line.
- `smith-ctx-claude/REFERENCE.md`: the catalog line, the two trigger-table
  entries, the pointer in the system-reminder list and the description entry
  go; the model-safeguard fallback section is added after "Model Routing".
- `smith-ctx-claude/skill-triggers.json`: the two entries of the retired skill.
- The router test of the trigger file: the two cases that expect the retired
  skill.
- `smith-guidance/SKILL.md`: one clause on a boundary the user set, added to
  the sentence "Silence or your own confidence is not a yes".
- `smith-settings/SKILL.md`: the three pointers go.
- `smith-worktree/SKILL.md`: the `git branch -D` fact.
- Left alone: the three result files under
  `smith-ctx-claude/references/instruction-enforcement/skill-trigger/`, and the
  documents under `docs/` dated before this change.

## Order of work

1. `docs(.deprecated): specify the retirement of smith-ctx-claude-mode-auto`.
2. `refactor(.deprecated): retire smith-ctx-claude-mode-auto`.

## Risks

- A test that lists skill folders or eval files fails once they move; the
  full runner catches it.
- The router test cases that expect the retired skill must go with the trigger
  entries, or the test fails.

## Proof

Run in the repository root.

7. `ls -d smith-ctx-claude-mode-auto` prints "No such file";
   `ls .deprecated/smith-ctx-claude-mode-auto` prints `SKILL.md` and
   `skill-trigger.json`; ``grep -c '^| `smith-ctx-claude-mode-auto`' .deprecated/README.md``
   prints 1.
8. `git grep -l smith-ctx-claude-mode-auto -- . ':!docs' ':!smith-ctx-claude/references/instruction-enforcement' ':!.deprecated'`
   prints nothing.
9. `git grep -c 'code.claude.com/docs/en/permission-modes' -- smith-ctx-claude/SKILL.md`
   prints 1; `git grep -n 'Model Safeguard Fallback' -- smith-ctx-claude/REFERENCE.md`
   prints one line; `git grep -n 'git worktree prune' -- smith-worktree/SKILL.md`
   prints the fact.
10. `sh tools/test/run.sh tests/smith-ctx-claude/scripts/skill-router.sh` passes and
    `git grep -n mode-auto -- smith-ctx-claude/skill-triggers.json` prints nothing.
11. `sh tools/test/run.sh --all` ends with no failure;
    `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0;
    `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
    prints `anchor-signatures PASS`.

12. `git grep -n -A2 'is not a yes' -- smith-guidance/SKILL.md` prints the
    sentence with the clause "lifted only by the user's own message"; at
    `origin/main` the clause is absent.

## Definition of done

As in the first section of this plan.

# 2026-12-08: Retire smith-ralph

One stack of four pull requests, merged bottom-up. Each layer is one commit.

## Files that change

1. Documents: this folder (the three files and
   `adr/2026-12-08-retire-ralph.md`) and the folder of the plan-injection
   test, `docs/smith-ctx-claude/scripts/inject-plan.sh/`.
2. The retirement: `git mv smith-ralph .deprecated/smith-ralph` and
   `git mv evals/smith-ralph/SKILL.md/skill-trigger.json .deprecated/smith-ralph/skill-trigger.json`;
   `.deprecated/README.md`: one row; `README.md` and
   `smith-ctx-claude/REFERENCE.md`: the catalog lines, the trigger-table
   entry, the description entry and the pointer under "Agent Teams".
   `smith-ctx-claude/skill-triggers.json` names no Ralph and stays.
3. Skill and reference texts: the pointer lines of `smith-automation`,
   `smith-mode-plan`, `smith-mode-plan-claude`, `smith-subagents`; the
   sections "Ralph Loop Integration" of `smith-dev` and of
   `smith-mode-plan-claude/references/HOOKS.md` (with "Ralph Exit Detection"),
   "Ralph Loop Commit Strategy" of `smith-git`, "Ralph Loop Memory
   Integration" of `smith-serena`; the rewritten sentences of
   `smith-automation`, `smith-gh-pr`, `smith-gh-pr/references/REVIEW-WORKFLOW.md`,
   `smith-ship`, `smith-recon`, `smith-review` and `HOOKS.md`; the code
   identifier example of `smith-placeholder`; the four eval prompts of other
   skills that name Ralph.
4. Hook code and tests: `lib-plan.sh` (two constants, an empty helper header,
   the file description), comments of `inject-plan.sh`, `enforce-clear.sh`,
   `on-session-clear.sh`; `tests/smith-ctx-claude/scripts/inject-plan.sh`
   (Tests 22 to 31, `create_ralph_state`, the guard and `SKIP` line, the
   header list, `TOTAL`, the `.ralph-resume-*` names in `set_aside` calls).
- Left alone: the three result files under
  `smith-ctx-claude/references/instruction-enforcement/skill-trigger/`.

## Order of work

1. `docs(.deprecated): specify the retirement of smith-ralph`
2. `refactor(.deprecated): retire smith-ralph`
3. `docs: remove Ralph from skill and reference texts`
4. `refactor(smith-ctx-claude): remove Ralph from hooks and tests`

## Risks

- A script that lists skill folders or eval files fails once they move; the
  runners catch it.
- A caller of a removed constant: none exists outside `lib-plan.sh`
  (`git grep -n -E 'RALPH_STATE_FILENAME|ORCH_STATE_PREFIX'`), so removing
  them changes no behaviour.
- The commit exception of a Ralph loop is gone from five rules; a loop that
  committed without a shown message now shows it.
- Layers 2 and 3 leave `git grep -i ralph` non-empty until layer 3 lands; the
  Proof of layer 2 is commands 13 and 18 only.

## Proof

Run in the repository root.

13. `git ls-files smith-ralph evals/smith-ralph` prints nothing;
    `ls .deprecated/smith-ralph` prints `SKILL.md agents references
    skill-trigger.json`; ``grep -c '^| `smith-ralph`' .deprecated/README.md``
    prints 1.
14. `git grep -l -i ralph -- . ':!docs' ':!.deprecated' ':!smith-ctx-claude/references/instruction-enforcement'`
    prints nothing (after layer 4; at `origin/main` it prints 33 files).
15. `git grep -n -i ralph -- smith-automation/SKILL.md smith-gh-pr/SKILL.md smith-ship/SKILL.md smith-recon/SKILL.md smith-review/SKILL.md smith-gh-pr/references/REVIEW-WORKFLOW.md`
    prints nothing; the rewritten sentences are those of the layer-3 diff.
    `git diff origin/main...HEAD -- smith-recon/SKILL.md smith-review/SKILL.md`
    shows them.
16. `sh tools/test/run.sh tests/smith-ctx-claude/scripts/inject-plan.sh` ends
    with `Results: 211/211 passed, 0 failed` and `ALL PASS`, and no
    `SKIP Tests 23-31` line; at `origin/main` it ends with `212/212`, a `SKIPPED:`
    line and `ALL PASS`.
17. `git grep -n -i -E 'ralph|RALPH' -- tests smith-ctx-claude/scripts` prints
    nothing.
18. `sh tools/test/run.sh --all` (which runs the `*.test.sh` files of
    `smith-ctx-claude/scripts/tests/`) and
    `sh smith-axiom-identifier/scripts/verify-anchors.sh` end with no failure;
    `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
    prints `anchor-signatures PASS`.

## Definition of done

As in the first section of this plan.
