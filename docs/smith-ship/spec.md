# smith-ship size signal — Spec

> The why is in `intent.md`; the order of work is in `plan.md`; the decisions
> are in `adr/`. The authoritative text is `smith-ship/SKILL.md`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then. A
scenario is carried out by the command under "Proof" of `plan.md`, which reads
the lines of `smith-ship/SKILL.md`.

## §split-signal

**EARS**: Where work is decomposed under "Decompose first", `smith-ship/SKILL.md`
shall state that a unit of about 400 changed lines or more is split.

**GWT**:
- Given the "Decompose first" bullet of `smith-ship/SKILL.md`
- When a reader looks for the size at which a unit is split
- Then the bullet says that a unit of about 400 changed lines or more is split

## §count

**EARS**: Where `smith-ship/SKILL.md` states the size, it shall define changed lines as the added plus deleted lines that `git diff --numstat «base»` reports, tests included.

**GWT**:
- Given the sentence that states the size
- When a reader looks for how the lines are counted
- Then the sentence names `git diff --numstat «base»`, added plus deleted, tests included, and names no exclusion

## §signal-not-block

**EARS**: The size rule of `smith-ship/SKILL.md` shall act at decomposition, before any branch exists, and shall not stop a pull request.

**GWT**:
- Given the bullet "Decompose first" with its size sentence
- When a unit exceeds the size after its branch exists
- Then no step, script or hook of `smith-ship` refuses the pull request for its size

## §source

**EARS**: Where `smith-ship/SKILL.md` states the size, it shall cite the Cisco chapter with its page numbers and URL.

**GWT**:
- Given the size sentence
- When a reader looks for its evidence
- Then it cites Cohen, "Code Review at Cisco Systems", pp. 80-81, with the URL of the book

## §no-lower-line

**EARS**: `smith-ship/SKILL.md` shall state no size below which a unit is acceptable.

**GWT**:
- Given the "Decompose first" bullet
- When it is read for a second number
- Then 400 is the only number in the size sentence
