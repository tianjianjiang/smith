---
status: proposed
date: 2026-12-24
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-opus-5-6"]
reviewers: []
supersedes: ["2026-12-23-instructions-link"]
superseded-by: []
---

# 2026-12-24-instructions-from-install — The plugin and the pi package deliver the always-loaded instructions

In the context of a plugin and a pi package that both install from GitHub, facing always-loaded instructions that still need a link to a checkout, the decision is to deliver them from the install, with one hook handler per file in Claude Code and one extension in pi, and against keeping the link, to achieve an install that needs no checkout and no `~/.smith`, accepting that a merged change arrives with an update command instead of a pull.

**Context.** The link of 2026-12-23-instructions-link was the only part of an install that needed a checkout; [2026-12-22-skills-in-plugin](2026-12-22-skills-in-plugin.md) and [2026-12-22-skills-in-package](../../package.json/adr/2026-12-22-skills-in-package.md) left the instructions outside the plugin and the package, which this record changes. In pi it brought the index alone, since pi does not expand an `@` line: a session with the link reported the text of `smith-guidance` absent (checked with pi 1.11.0). Claude Code adds the `additionalContext` of a `SessionStart` hook to the session and that of a `SubagentStart` hook to the subagent, each capped at 10,000 characters (https://code.claude.com/docs/en/hooks). `AGENTS.md` and the skills it names are above that cap together and below it one by one. The built-in `Explore`, `Plan` and `web-fetch` subagents start without the `CLAUDE.md` files (https://code.claude.com/docs/en/sub-agents).

**Decision drivers.** One install step per harness; the same always-loaded set in both; one place that names the set, the "Always loaded" line of `AGENTS.md`.

**Considered options.**

- Keep the link. Pro: no new mechanism. Con: needs a checkout, and in pi brings the index alone.
- One hook that prints everything. Pro: one entry. Con: over the cap, so Claude Code passes on a preview only.
- One handler per file, and a pi extension. Pro: every file arrives whole. Con: an always-loaded file must stay below the cap, and a change of the set changes `hooks.json` too; a test checks both.

**Decision outcome.** Chosen option: one handler per file, and a pi extension that writes a section of the system prompt. The handlers run on `startup`, `clear` and `compact`, not on `resume` or for a fork, whose history already holds the text, and not for `Explore`, `Plan` and `web-fetch`, which got no `CLAUDE.md` before either.

**Consequences.** A profile that keeps the link or an import loads the instructions twice until it is removed, and so does a session inside this repository, whose own `CLAUDE.md` names the same files. In Claude Code a failed handler shows as a hook error, and that file is missing from the session; in pi a file that cannot be read leaves out the whole section, and pi shows the error. A subagent whose definition sets `omitClaudeMd` now gets the instructions, because the matcher sees only its name. When a subagent is compacted, what its hooks added is summarized with the conversation (https://code.claude.com/docs/en/context-window), and `SubagentStart` adds it again only at its next run.
