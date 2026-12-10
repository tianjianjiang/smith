---
status: accepted
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-trash-hint-fallback — The hint names a command only where it works

In the context of the session-clear hook telling the agent how to remove a restored checkpoint flag, facing a `/usr/bin/trash` command whose path can be a truncated copy and whose program is absent outside macOS, the decision is for a hint that probes the program and falls back to a move into a `mktemp -d` folder that prints the folder and gives the move back, and against a macOS-only hint, against the probe alone and against a silent move, to achieve a hint that is true on every platform and whose move can be undone, accepting one more branch in the hook and an undo that lasts until the operating system cleans the folder.

**Context.** `smith-ctx-claude/scripts/on-session-clear.sh` prints the plans folder through `_mr_clean`, which cuts it at 300 characters and removes control characters. `smith-removal/SKILL.md` "Limits" states that `/usr/bin/trash` exists on macOS 15 and later and that elsewhere a file is moved into a scratch folder made with `mktemp -d`, whose path is printed and from which the file is restored before the operating system cleans that folder (macOS removes items not accessed for some days; Linux at reboot or by `systemd-tmpfiles`). `mv -n … "$(mktemp -d)/"` prints no destination, so it is not reliably undoable.

**Decision drivers.** A hint that cannot work is worse than none; one rule for every platform; follow the platform rule of `smith-removal/SKILL.md`; every operation can be undone; no erasing command.

**Considered options.**

- Probe `/usr/bin/trash` and otherwise give no command. Pro: smallest change. Con: leaves the agent without a way to remove the flag on Linux.
- Give the hint on macOS only. Pro: no new branch for other systems. Con: a Linux session still receives a flag it is told nothing about.
- Probe `/usr/bin/trash` and otherwise give `mv -n` into a `mktemp -d` folder without printing it. Pro: works on both. Con: the destination is unknown, so the move cannot be undone.
- Probe `/usr/bin/trash` and otherwise create the folder, move into it, print it and give the move back. Pro: works on both and can be undone, as `smith-removal/SKILL.md` prescribes. Con: one more branch and a longer command.

**Decision outcome.** Chosen option: probe, then fall back to `d=$(mktemp -d) && mv -n "«plans»/.pending-memory-restore-«flag»" "$d/" && printf '%s\n' "$d"`, with the undo `mv -n "$d/.pending-memory-restore-«flag»" "«plans»/"` and a note that the operating system cleans that folder later, because it is the platform rule the repository already holds. When the displayed folder differs from the real folder, no command is given on any platform, since no printed path would be right; the hint asks for the flag to be moved out of the plans folder, to the Trash or into a `mktemp -d` folder whose path is printed, and for the flag to be restored before the operating system cleans that folder. It gives no command where it says none can be given.

**Consequences.** The hook has three hint forms: trash, move with its undo, and no command. A test seam, `SMITH_TRASH_PROBE`, names the path probed in place of `/usr/bin/trash` so the tests can run on a system with or without it.
