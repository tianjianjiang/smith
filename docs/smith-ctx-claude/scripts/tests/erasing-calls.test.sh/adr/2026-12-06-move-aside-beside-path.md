---
status: accepted
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-move-aside-beside-path — moveAside falls back to a folder beside the path when the rename crosses devices

In the context of `smith-ctx-claude/scripts/tests/lib/move-aside.mjs`, facing a rename into the temporary folder that fails with `EXDEV` when the path is on another device, the decision is for retrying the rename into a fresh folder beside the path, and against copying then removing the source and against failing, to achieve a move that stays a rename and so stays undoable, accepting that the moved path then sits beside its old place and not under the temporary folder.

**Context.** `moveAside` renames a path into a fresh folder under the operating system's temporary folder. A rename cannot cross devices. A copy followed by removal of the source is an erasing step, which `smith-undoable/SKILL.md` allows only as a move or `/usr/bin/trash`.

**Decision drivers.** Every operation must be undoable; no erasing call in a helper whose purpose is to avoid one; the helper's callers only need the returned path.

**Considered options.**

- Copy, then move the source to the Trash. Pro: lands in the temporary folder. Con: needs the Trash on macOS only, and a copy of a large tree.
- Retry into a fresh folder beside the path. Pro: same device, a rename again, no new dependency. Con: the folder is left beside the path.
- Let the error through. Pro: no change. Con: the helper fails on a machine whose temporary folder is on another volume.

**Decision outcome.** Chosen option: retry beside the path. An `ENOENT` still returns `undefined`; an error other than `EXDEV` and `ENOENT` is thrown unchanged; when the retry also fails with `EXDEV` the error is thrown and the path stays in place.

**Consequences.** For the live evaluations that call `moveAside`, the folder beside the path is in the evaluation profile's `plans` folder, and `smith-ctx-claude/scripts/on-session-clear.sh` and `smith-ctx-claude/scripts/on-session-compact.sh` read flags only directly in that folder, so a moved flag is not read again. The rename function is a second, optional parameter, so a test can fail it with `EXDEV` without a second device. A cross-device move as a call the scan or the guard treats as erasing is not decided here (`docs/smith-ctx-claude/scripts/tests/erasing-calls.test.sh/intent.md`).
