# Plan: Serena's root stays at the primary checkout

> What and why: [intent.md](intent.md). Requirements: [spec.md](spec.md).

## Files that change

- `smith-serena/SKILL.md`, `smith-serena/references/HOOKS.md`,
  `smith-worktree/SKILL.md`, `README.md`: the rule and the safety-net wording.
- `smith-serena/scripts/link-worktree-memories.sh`: the refusal message.
- `tests/smith-serena/scripts/link-worktree-memories.sh`: one assertion.
- `docs/smith-serena/`: these documents.

## Order of work

1. Documents (this folder).
2. Test assertion for SR-4, red against the old message.
3. Text and message change, green.

## Risks

- Wording drift between the four texts: the `grep` commands under Proof
  find any file that still calls a worktree root supported.

## Proof

- `sh tests/smith-serena/scripts/link-worktree-memories.sh` ends with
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
- `sh tools/test/run.sh --all` still ends with `ALL PASS`.

The definition of done is the one above.

## Addendum 2026-12-10: the checkpoint before a restart is conditional

### Files that change

- `smith-serena/SKILL.md`: the bullet "Session started in a worktree".
- `docs/smith-serena/adr/2026-11-24-serena-root-primary.md`: `status:
  accepted`, first option made conditional.
- `docs/smith-serena/`: intent, spec (SR-2 reworded, SR-6 added) and this
  addendum.

### Order of work

1. Documents, committed first.
2. The bullet and the ADR.

### Risks

- The bullet's meaning drifts from the ADR's first option: both are checked
  against SR-6 by the commands below.

### Proof

- `grep -n "only when the session already" smith-serena/SKILL.md`
  prints one line (SR-6).
- `grep -n "only when a checkpoint was" smith-serena/SKILL.md`
  prints one line (SR-6).
- `grep -n "^status: accepted" docs/smith-serena/adr/2026-11-24-serena-root-primary.md`
  prints one line.
- `grep -n "link-worktree-memories" smith-serena/SKILL.md` names the hook in
  the bullet.

The definition of done is the one above.

## 2026-12-18: the Basic-Memory bullet points to smith-bm

The bullet of `smith-serena/SKILL.md` that described the Basic-Memory store is now a pointer to `smith-bm`, and the line that Serena memories are typically gitignored moved here from `smith-checkpoint`. The plan is [`docs/smith-bm/plan.md`](../smith-bm/plan.md).
