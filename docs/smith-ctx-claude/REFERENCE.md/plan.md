# Plan: correct the stale auto-mode claim in smith-ctx-claude/REFERENCE.md

> What and why: [intent.md](intent.md). Requirements: [spec.md](spec.md).

## Files that change

- `smith-ctx-claude/REFERENCE.md`: the `auto` entry of "Permission Modes".
- `docs/smith-ctx-claude/REFERENCE.md/`: these documents.

## Order of work

1. Documents (this folder).
2. Text change in `smith-ctx-claude/REFERENCE.md`.

## Risks

- The official page changes again: the entry cites its URL so a reader can
  recheck.

## Proof

- `grep -c -E 'v2\.1\.83|Max/Team/Enterprise/API' smith-ctx-claude/REFERENCE.md`
  prints `0` (RF-1); on `origin/main` it prints `1`.
- `grep -n 'v2.1.283' smith-ctx-claude/REFERENCE.md` prints the `auto` entry
  (RF-1).
- `grep -n 'settings.local.json' smith-ctx-claude/REFERENCE.md` prints the
  `auto` entry (RF-2).

## Definition of done

Required of every change in this repository; each source holds the
checks, not this plan:

- `smith-dev/SKILL.md`: quality gates and the repository's test command pass.
- `smith-preflight/SKILL.md`: verdict GO.
- `smith-review/SKILL.md`: review converged, receipt written.
- `smith-secret-guard-local/SKILL.md`: scan of the diff, commit messages,
  branch name and pull request title is clean.
