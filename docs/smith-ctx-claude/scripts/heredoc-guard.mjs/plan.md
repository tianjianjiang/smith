# Plan: heredoc-guard for Claude Code

> What is asked for, in `intent.md`; what must hold, in `spec.md`. The order
> of work and the risks are those of
> `docs/smith-git/scripts/lib/incomplete-heredocs.mjs/plan.md`.

## Files that change

- `smith-ctx-claude/scripts/heredoc-guard.mjs` (new), shaped like
  `smith-ctx-claude/scripts/erase-guard.mjs`.
- `tests/smith-ctx-claude/scripts/heredoc-guard.sh` (new).
- `smith-ctx-claude/SKILL.md`, `smith-ctx-claude/references/HOOKS.md`.

## Proof

- `sh tests/smith-ctx-claude/scripts/heredoc-guard.sh` prints
  `PASS: claude heredoc-guard`; before the file exists it fails.

## Definition of done

As in `docs/smith-git/scripts/lib/incomplete-heredocs.mjs/plan.md`.
