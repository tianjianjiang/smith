---
status: accepted
date: 2026-12-08
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: ["2026-12-06-keep-gate-and-launcher"]
superseded-by: []
---

# 2026-12-08-orca-successor-profile-guard — Start the successor of an Orca session with `orca agent launch`, behind a profile guard

In the context of the successor launch of `enforce-clear.sh`, facing a foreground session hosted in Orca that today ends with `/clear` typed by the user, the decision is to start the successor with `orca agent launch --agent «the same agent» --worktree current` when the session is hosted in Orca and its profile is shown to stay the same, and otherwise to start none and tell the user to `/clear`, and against keeping `claude --bg` as the only launcher, to achieve a reset in an Orca host that needs no typing and never changes the account, accepting that a launch which a shell function or alias remaps cannot be seen from the hook.

**Context.** `orca agent launch --agent claude` starts the agent the way a new agent tab does and has no option for a profile or an environment. `orca account select` states that it selects "the account new agent launches use on this Orca host", so a launch follows Orca's selected account, not the profile of the session it continues. A process in an Orca terminal has `ORCA_TERMINAL_HANDLE`; a background session has none (`evals/smith-ctx-claude/references/auto-context-reset/README.md`, "What a process in an Orca terminal knows about its terminal"). `claude --bg` started by the hook inherits the hook's environment, so its profile is the session's. The member `smith-ctx-orca` holds the Orca side and is agent-agnostic; `smith-ctx-claude` holds the Claude Code mechanics and the guard.

**Decision drivers.** A successor never changes profile; no launch that cannot be shown safe; today's foreground behaviour as the fallback; the least change that can be undone.

**Considered options.**

- Keep `claude --bg` only ([2026-12-06-keep-gate-and-launcher](2026-12-06-keep-gate-and-launcher.md)). Con: an Orca session still needs `/clear` typed.
- Launch through `orca agent launch` with no guard. Con: the successor can run under another account.
- Launch through `orca terminal create --command` with `CLAUDE_CONFIG_DIR` set. Con: the agent is then started by a command of the hook, not by the member's launcher, and the guard question moves into that command line.

**Decision outcome.** Chosen option: launch through `orca agent launch` behind the guard. A session is hosted in Orca when `ORCA_TERMINAL_HANDLE` is non-empty in the hook. Its profile is shown to stay the same when `CLAUDE_CONFIG_DIR` is unset in the hook and `orca account list --agent claude --json` reports `activeAccountId` as null, that is the provider's own sign-in. Every other case, including a missing `orca`, a failing account query and a set profile variable, starts no successor and leaves today's text. A background session keeps `claude --bg`.

**Consequences.** A shell function or alias that remaps `claude` in the terminal Orca opens is a named limit: the hook cannot see it, so a launch it remaps may run under another profile. The hook queries Orca on a stop at or above the threshold, and on the older path on a continuation stop of a session with no state record, at any level. `smith-ctx-claude/SKILL.md` "Stop Hook (60%)" and `smith-mode-plan-claude/references/HOOKS.md` describe the behaviour; `smith-ctx-orca` points to them. No fallback to T3 Code is built.
