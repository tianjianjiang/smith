---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-08-destination-keeps-data — A move is undoable only while its destination keeps the data

In the context of the rule that every removal is a move or a move to the Trash, facing a move into a folder whose program deleted the moved files on its own cleanup schedule, the decision is that a move counts as undoable only while its destination keeps what was moved, so that before a move into such a folder the rules of that program are read and a copy is kept outside both places until the data has survived the program's next cleanup, and against treating every move as undoable and against forbidding moves into other programs' folders, to achieve a removal that can still be reversed when the data is wanted back, accepting that such a move is asked first and costs a copy.

**Context.** `smith-removal/SKILL.md` "Limits" lists how an erase is done as a move. A move places the data in the destination; whether it stays there depends on the program that owns the destination. A cleanup by that program ends the undo without any action of the agent.

**Decision drivers.** Every operation must be reversible; the always-loaded skill stays short; the rule must hold for folders the repository does not know.

**Considered options.**

- Treat every move as undoable. Pro: no new text. Con: the incident shows it is false for a cleaned destination.
- Forbid moves into folders that another program cleans. Pro: no data at risk. Con: such a folder is sometimes the only place available, and the rule would have to list the folders.
- Undoable only while the destination keeps the data; read the rules, keep a copy, ask first until the data has survived. Pro: general, and needs no list. Con: one more bullet and a copy per move.

**Decision outcome.** Chosen option: the third. The bullet sits right after the `mv -n` bullet of "Limits" in `smith-removal/SKILL.md`, in the words of that file.

**Consequences.** `smith-removal/SKILL.md` grows by one bullet and one clause on the scratch folder. A move into a folder cleaned by another program is asked first, as an irreversible action is, until the copy outside both places has outlived that program's next cleanup.
