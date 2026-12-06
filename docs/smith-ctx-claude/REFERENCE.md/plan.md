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

## 2026-12-07: verified subagent delivery facts (pull request 330)

Revises pull request 330 in place (requirements RF-3 to RF-7 of
[spec.md](spec.md)). No decision of this change outlives it, so it has no ADR.

### Files that change

- `smith-ctx-claude/REFERENCE.md`: "Agent Features" Subagents entry and the
  event taxonomy.
- `smith-ctx-claude/SKILL.md`: the event list.
- `smith-ralph/references/ORCHESTRATION.md`: tool name, window, step 5.
- `docs/smith-ctx-claude/REFERENCE.md/`: these documents.

### Order of work

1. Documents (this section).
2. Facts of the pull request, re-read from the three official pages, with the
   foreground-waiting restart step and the `web-fetch` exception added, and
   the nested-subagent and changelog claims corrected to the page text.
3. Orchestration page: `Agent` and step 5.

### Risks

- The pages change again: the entry gives their addresses and the date read.
- The entry grows long; each bullet is one fact a reader acts on.

### Proof

- `grep -c -E '200k|run_in_background' smith-ctx-claude/REFERENCE.md` prints
  `1`: the only hit is the `Bash(run_in_background)` line of the event
  taxonomy, none is in the Subagents entry (RF-3).
- `grep -n 'completion notification' smith-ctx-claude/REFERENCE.md` prints the
  background-default bullet (RF-3).
- `grep -n '2026-12-07' smith-ctx-claude/REFERENCE.md` prints the entry
  heading and the not-stated bullet (RF-4, RF-5).
- `grep -n -i 'background.subagent$' smith-ctx-claude/SKILL.md` prints the
  wrapped phrase of the event list, and
  `grep -n 'Background subagent completion' smith-ctx-claude/REFERENCE.md`
  prints the taxonomy line (RF-6).
- `grep -c -E 'Task tool|Task\(subagent_type|200k'
  smith-ralph/references/ORCHESTRATION.md` prints `0` (RF-7).
- `smith-ctx-claude/scripts/tests/run.sh` on the touched files passes.

### Definition of done

Same entries as above (`smith-dev`, `smith-preflight`, `smith-review`,
`smith-secret-guard-local`).
