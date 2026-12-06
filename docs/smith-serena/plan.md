# Plan: Serena's root stays at the primary checkout

> What and why: [intent.md](intent.md). Requirements: [spec.md](spec.md).

## Files that change

- `smith-serena/SKILL.md`, `smith-serena/references/HOOKS.md`,
  `smith-worktree/SKILL.md`, `README.md`: the rule and the safety-net wording.
- `smith-serena/scripts/link-worktree-memories.sh`: the refusal message.
- `smith-serena/scripts/tests/link-worktree-memories.test.sh`: one assertion.
- `docs/smith-serena/`: these documents.

## Order of work

1. Documents (this folder).
2. Test assertion for SR-4, red against the old message.
3. Text and message change, green.

## Risks

- Wording drift between the four texts: the `grep` commands under Proof
  find any file that still calls a worktree root supported.

## Proof

- `sh smith-serena/scripts/tests/link-worktree-memories.test.sh` ends with
  `ALL PASS`; against the `origin/main` script before this change it prints
  `FAIL: warning does not send the user to the primary checkout`.
- `grep -n "never at a worktree" smith-serena/SKILL.md` prints one line (SR-1).
- `grep -n "safety net" smith-serena/references/HOOKS.md smith-worktree/SKILL.md README.md`
  prints a line from each file (SR-3).
- `grep -rn "Serena roots there;" smith-serena smith-worktree README.md`
  prints nothing.

## Definition of done

Required of every change in this repository; each source holds the
checks, not this plan:

- `smith-dev/SKILL.md`: quality gates and the repository's test command pass.
- `smith-preflight/SKILL.md`: verdict GO.
- `smith-review/SKILL.md`: review converged, receipt written.
- `smith-secret-guard-local/SKILL.md`: scan of the diff, commit messages,
  branch name and pull request title is clean.

## Addendum 2026-12-06: a mid-session MCP restart

### Files that change

- `smith-serena/SKILL.md`: one bullet in "Worktrees and Serena's Root".
- `docs/smith-serena/`: this addendum and
  [the registry-prune record](adr/2026-12-06-no-registry-prune.md).

### Order of work

1. Documents, committed first.
2. The bullet.

### Risks

- The root after a restart is not verified (see HOOKS.md "Known limits"), so
  the bullet tells the reader to check, not what the root is.

### Proof

- `grep -n "get_current_config" smith-serena/SKILL.md` prints one line (SR-5).
- `grep -n "/reload-plugins" smith-serena/SKILL.md` prints one line (SR-5).
- `sh smith-serena/scripts/tests/run-all.sh` still ends with `ALL PASS`.

The definition of done is the one above.
