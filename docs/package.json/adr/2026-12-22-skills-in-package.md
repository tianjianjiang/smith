---
status: accepted
date: 2026-12-22
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: ["2026-12-18-package-manifest"]
superseded-by: []
---

# 2026-12-22-skills-in-package — The smith skills ship in the pi package, and the settings entry for them is dropped

In the context of making pi offer the smith skills, facing a second hand-made step (a `skills` entry in the user's pi settings that names the checkout) beside the package that already carries the extensions, the decision is for the skills listed in the `pi` manifest of the same root `package.json`, and against a link of the skill folders into pi's skills folder and against keeping the settings entry, to achieve one install for extensions and skills, accepting that the person who owns the settings must drop the old entry once.

**Context.** A pi package may declare `extensions`, `skills`, `prompts` and `themes` under the `pi` key, with glob patterns and exclusions (https://github.com/earendil-works/pi/blob/v1.10.0/packages/coding-agent/docs/packages.md). The root `package.json` already carries the extensions ([2026-12-18-package-manifest](2026-12-18-package-manifest.md)). A link of a skill root leaked the skills of other repositories and dirtied the checkout, and the same page says a linked resource root needs a direct listing.

**Decision drivers.** One install for one checkout; no skill of another repository offered; nothing in the checkout changed by an install; a new skill folder needs no edit of a list.

**Considered options.**

- List the skills in the manifest of the root `package.json`. Pro: one install, one checkout, no link. Con: the manifest gains a second list.
- Keep the `skills` entry in the settings. Pro: no change. Con: a second hand step that can name a different checkout than the extensions.
- Link the skill folders into pi's skills folder. Pro: no manifest change. Con: it leaked other repositories' skills and dirtied the checkout.

**Decision outcome.** Chosen option: the `pi` manifest of the root `package.json` names the skills; once the package carries them, the `skills` entry for the checkout is removed from the user's pi settings.

**Consequences.** This record replaces [2026-12-18-package-manifest](2026-12-18-package-manifest.md), whose outcome allowed no `pi` field but `extensions`. What that record decided stands unchanged: the repository is a local pi package, the extensions are named by the one pattern `smith-ctx-pi/scripts/*.mjs`, and an entry file that imports the extensions is rejected. `pi install «local path»` or `pi install git:github.com/tianjianjiang/smith` gives extensions and skills together. A checkout named both as a package and by a `skills` entry is offered once (checked on pi 1.10.0), so the order of the switch is install first and drop the entry after. `AGENTS.md` is not a package resource and stays a separate step.
