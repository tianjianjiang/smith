---
status: proposed
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-volatile-paths-without-job-dir — The pi volatile-artifact-guard watches /tmp and Downloads only

In the context of the volatile-artifact-guard for pi, facing a Claude Code hook that also watches a job folder named by a Claude Code variable, the decision is for watching `/tmp`, `/private/tmp` and the Downloads folder of the user, and against reading that variable, to achieve a guard that reads no Claude Code variable, accepting that a pi session writes nothing to a job folder that is watched.

**Context.** The job folder belongs to Claude Code. The core takes extra prefixes as a parameter, which the hook sets from its variable and the pi adapter leaves empty. The hook's closing words name `/smith-checkpoint`, a Claude Code command; the pi text ends "before you stop."

**Decision drivers.** Independence of the pi side from Claude Code; a text without a harness command.

**Considered options.**

- Fixed prefixes only. Pro: nothing Claude Code in pi.
- Read the Claude Code variable. Con: ties pi to Claude Code.

**Decision outcome.** Chosen option: fixed prefixes only, in `smith-ctx-pi/scripts/volatile-artifact-guard.mjs`, over `smith-removal/scripts/lib/volatile-paths.mjs`.

**Consequences.** The pi notice is shown at the end of a run, once for each distinct list.
