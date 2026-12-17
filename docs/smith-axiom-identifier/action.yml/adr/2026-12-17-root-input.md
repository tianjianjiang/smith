---
status: accepted
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-root-input — The action takes one optional input, root

In the context of a composite action that checks the caller's checkout, facing a test that needs a fixture repository outside the workspace, the decision is one optional input `root` with the default `.`, passed to the script's own `ROOT` argument, and against no input and against an input per script option, to achieve a CI test of a valid and a stale checkout that does not change the workspace, accepting that the action has an interface to keep.

**Context.** `verify-anchors.sh` takes an optional `ROOT`, a folder inside the checkout to check. A step that runs an action by `uses:` cannot set a working directory, so without an input the action can check only the folder it runs in. The caller's checkout is that folder by default.

**Decision drivers.** The test of the action runs both a valid and a stale checkout; the smallest interface; an addition later is a compatible change.

**Considered options.**

- One input `root`, default `.`. Pro: the fixtures sit in the runner's temporary folder, and a caller whose checkout is not at the workspace root can name it. Con: one input to keep.
- No input. Pro: no interface. Con: the stale fixture would have to be put into the workspace the other steps use.
- An input for `--signatures` or other options. Con: signatures stay smith's own check; no caller asked for another option.

**Decision outcome.** Chosen option: `root`, default `.`. The action runs the script in default mode only. The value reaches the script through an environment variable, not through the script text. A value that begins with `-` is refused with exit status 2, because the script would read it as an option such as `--signatures` or `--help`; a folder whose name begins with a dash is passed as `./«name»`.

**Consequences.** Removing or renaming `root`, or changing its default, is a change after which a caller's passing workflow can fail. A new optional input is a compatible change.
