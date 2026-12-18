# Plan: heredoc-guard for pi

> What is asked for, in `intent.md`; what must hold, in `spec.md`. The order
> of work and the risks are those of
> `docs/smith-git/scripts/lib/incomplete-heredocs.mjs/plan.md`.

## Files that change

- `smith-ctx-pi/scripts/heredoc-guard.mjs` (new), over `guardExtension` of
  `smith-ctx-pi/scripts/lib/guard.mjs`.
- `tests/smith-ctx-pi/scripts/heredoc-guard.sh` (new).
- `smith-ctx-pi/SKILL.md`, `smith-ctx-pi/references/EXTENSIONS.md`.

## Proof

- `sh tests/smith-ctx-pi/scripts/heredoc-guard.sh` prints
  `PASS: pi heredoc-guard; pi loads it`; before the file exists it fails.

## Definition of done

As in `docs/smith-git/scripts/lib/incomplete-heredocs.mjs/plan.md`.
