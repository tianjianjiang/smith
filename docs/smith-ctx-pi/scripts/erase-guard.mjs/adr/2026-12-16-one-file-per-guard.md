---
status: accepted
date: 2026-12-16
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-16-one-file-per-guard — Each pi guard is its own extension file

In the context of several pi guards, facing a choice between one entry file that loads all of them and one file per guard, the decision is for one extension file per guard, named by its absolute path in the pi settings, and against an entry file that imports every adapter, to achieve guards that do not depend on each other, accepting that pi skips a guard that fails to load with only a warning.

**Context.** Pi collects a load error and continues with the other extensions, so a failing guard file is silently dropped. An entry file that lists every guard would couple the guards: one list to keep, one import failure for all. Claude Code registers one script per hook.

**Decision drivers.** Independent guards; one hook per script as on Claude Code; a failure that shows before it matters.

**Considered options.**

- One file per guard. Pro: no coupling, individual switching in the settings.
- One entry file importing each adapter. Con: couples the guards and needs a stub to keep a failed adapter blocking.

**Decision outcome.** Chosen option: one file per guard. `smith-ctx-pi/references/EXTENSIONS.md` says that a guard which fails to load is skipped with a warning, and the test of each pi extension of the skill (`tests/smith-ctx-pi/scripts/`) loads it with pi's own loader, through `tools/test/helpers/pi-loader.sh`, and fails when one does not load.

**Consequences.** The settings list one path per guard, which the person who installs them writes. A load failure on a machine without the test shows only as pi's warning.
