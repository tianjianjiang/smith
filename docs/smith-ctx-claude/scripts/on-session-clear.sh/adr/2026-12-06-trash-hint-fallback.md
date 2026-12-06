---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-trash-hint-fallback — The hint names a command only where it works

In the context of the session-clear hook telling the agent how to remove a restored checkpoint flag, facing a `/usr/bin/trash` command whose path can be a truncated copy and whose program is absent outside macOS, the decision is for a hint that probes the program and falls back to `mv -n` into a `mktemp -d` folder, and against a macOS-only hint and against the probe alone, to achieve a hint that is true on every platform, accepting one more branch in the hook.

**Context.** `smith-ctx-claude/scripts/on-session-clear.sh` prints the plans folder through `_mr_clean`, which cuts it at 300 characters and removes control characters. `smith-undoable/SKILL.md` states that `/usr/bin/trash` exists on macOS 15 and later and that elsewhere a file is moved into a scratch folder made with `mktemp -d`.

**Decision drivers.** A hint that cannot work is worse than none; one rule for every platform; follow the platform rule of `smith-undoable/SKILL.md`; no erasing command.

**Considered options.**

- Probe `/usr/bin/trash` and otherwise give no command. Pro: smallest change. Con: leaves the agent without a way to remove the flag on Linux.
- Give the hint on macOS only. Pro: no new branch for other systems. Con: a Linux session still receives a flag it is told nothing about.
- Probe `/usr/bin/trash` and otherwise give `mv -n` into a `mktemp -d` folder. Pro: works on both, as `smith-undoable/SKILL.md` prescribes. Con: one more branch.

**Decision outcome.** Chosen option: probe, then fall back to the move, because it is the platform rule the repository already holds. When the displayed folder differs from the real folder, no command is given on any platform, since no printed path would be right; the hint asks for the flag to be moved out of the plans folder.

**Consequences.** The hook has three hint forms: trash, move, and no command. A test seam, `SMITH_TRASH_PROBE`, names the path probed in place of `/usr/bin/trash` so the tests can run on a system with or without it.
