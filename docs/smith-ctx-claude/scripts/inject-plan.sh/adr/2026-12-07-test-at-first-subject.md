---
status: proposed
date: 2026-12-07
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-07-test-at-first-subject — A test of three scripts sits at the path of the first it names

In the context of putting `smith-ctx-claude/scripts/test-inject-plan.sh` under the runner, facing a file of 211 cases that tests three scripts, `inject-plan.sh`, `enforce-clear.sh` and `on-session-clear.sh`, the decision is to move it unchanged to `tests/smith-ctx-claude/scripts/inject-plan.sh`, and against splitting it into three files and against keeping it where it is under a `.test.sh` name, to achieve a test that the runner finds and whose path names a subject that exists, accepting that the path names one of three subjects.

**Context.** `docs/test-tooling/layout/adr/2026-12-06-tests-mirror-subjects.md` puts a test at the path of its subject. The file's name and its first line name `inject-plan.sh`; no other test of `inject-plan.sh` exists under `tests/`. `tests/smith-ctx-claude/scripts/enforce-clear.sh` already tests `enforce-clear.sh` and cannot take the file's name.

**Decision drivers.** The runner must find the file; no new name; the cases stay as they are; the move can be undone.

**Considered options.**

- Move it to the path of `inject-plan.sh`. Pro: one `git mv`, history follows, no new name. Con: two of its three subjects are not in the path.
- Split it into one file per subject. Pro: each path names its one subject. Con: 6,300 lines whose cases share fixtures and helpers are cut apart, and the cut is a change of its own.
- Keep the path and rename it to end in `.test.sh`. Pro: no move. Con: it stays outside `tests/`, against the direction of the layout plan.

**Decision outcome.** Chosen option: move it to the path of `inject-plan.sh`, because it changes least and a later split can start from it.

**Consequences.** The documents of the file are at `docs/smith-ctx-claude/scripts/inject-plan.sh/`. A reader looking for a test of `on-session-clear.sh` finds this file by its header, which lists every subject.
