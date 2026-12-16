---
status: superseded
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: ["2026-12-08-orca-successor-profile-guard"]
---

# 2026-12-06-keep-gate-and-launcher — Keep the dispatch gate and the `claude --bg` launcher

In the context of the successor launch of `enforce-clear.sh`, facing a request for a foreground Orca session, the decision is to keep the gate (a background session only) and the `claude --bg` launcher, and against starting the successor with `orca agent launch`, to achieve a successor that always runs under the profile of the session it continues, accepting that a reset in a foreground Orca session still ends with `/clear`.

**Context.** `orca agent launch --agent claude` types a bare `claude` in a new terminal. The hook cannot make that command use the `CLAUDE_CONFIG_DIR` of the session it continues, so the successor could run under another account. `claude --bg` started by the hook inherits the environment of the hook.

**Decision drivers.** A successor never changes profile; a session never appears where it was not dispatched today; the least change that can be undone.

**Considered options.**

- Keep the gate and `claude --bg`.
- Launch through `orca agent launch` where the session is hosted in Orca, widening the gate to foreground sessions. Con: every foreground Orca session would open a tab on its own, and the profile is not carried over.
- Launch through `orca agent launch` behind the present gate. Con: the profile is still not carried over.

**Decision outcome.** Chosen option: keep the gate and `claude --bg`, because only it keeps the profile of the session. A foreground Orca successor waits for a way to carry the profile.

**Consequences.** The question stays open in `intent.md` for the owner.
