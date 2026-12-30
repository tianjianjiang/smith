---
status: proposed
date: 2026-12-23
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-23-skill-folder-paths — A skill names its scripts by its own folder

In the context of skills that run their scripts from a Claude Code profile's skills folder, facing a plugin that makes that folder's link redundant and a second harness that has no such folder, the decision is to name a script by `${CLAUDE_SKILL_DIR}`, the folder that holds the `SKILL.md`, and a script of another skill by the sibling folder `${CLAUDE_SKILL_DIR}/../«skill»`, with one sentence in each skill that says what the variable is for a harness that does not replace it, and against a fixed path to the checkout, to achieve text that works through a link, a plugin or a checkout, accepting that the text holds a variable that pi leaves as written.

**Context.** The present form, `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/«skill»/scripts/«script»`, resolves only through the link from the profile's skills folder to the checkout, and was chosen to keep the line one non-compound call for the worktree-isolation guard (commit `d738a980`) and to keep evaluation profiles apart from the installed copy. Claude Code replaces `${CLAUDE_SKILL_DIR}` in a skill's text, `!` lines included (https://code.claude.com/docs/en/skills, "Available string substitutions": "Use this in bash injection commands"); checked live in a scratch plugin, `${CLAUDE_SKILL_DIR}/../«sibling»/scripts/«script»` ran too. pi asks for paths relative to the skill's folder (pi `docs/skills.md`). The sibling folders sit side by side in a checkout, a plugin copy and a link.

**Decision drivers.** One text for both harnesses; no dependence on a link or on the checkout's location; the evaluation profiles stay isolated; the live-state lines stay one plain call.

**Considered options.**

- `${CLAUDE_SKILL_DIR}` with one sentence. Pro: documented, works for the evaluation profiles because it becomes the checkout's path. Con: pi leaves it as written, so the sentence carries the meaning there.
- `$HOME/.smith/«skill»/scripts/«script»`. Pro: runs as written in both harnesses. Con: pins the checkout's location and names the installed copy, which the evaluation profile rule refuses.
- `${CLAUDE_SKILL_DIR:-$HOME/.smith/…}`. Pro: looks like both. Con: Claude Code replaces only the plain form and does not export the variable to the shell, so it behaves as the previous option and adds a default expansion to a line that must stay plain.

**Decision outcome.** Chosen option: `${CLAUDE_SKILL_DIR}`. A script that needs a sibling skill finds it from its own location, as `verify-review-receipt.sh` already does. A test fails when a skill or script runs a skill through a profile's skills folder.

**Consequences.** Removing a profile's link no longer stops a skill script. A new skill that needs a script follows the same form. The sentence in each skill is skill text that the owner reviews with the change.
