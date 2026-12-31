---
status: proposed
date: 2026-12-23
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-23-skills-pattern — The package names its skills by the one pattern smith-*

In the context of listing the skills in the `pi` manifest ([2026-12-22-skills-in-package](2026-12-22-skills-in-package.md)), facing 55 skill folders at the repository root beside `.deprecated/`, which holds retired skills, and links that a checkout may hold to skill folders of other repositories, the decision is for the single pattern `smith-*`, and against listing each folder and against the root `.` or a `skills/` folder, to achieve a manifest that follows the folders and loads no retired skill and no skill of another repository, accepting that a folder named `smith-«name»-local` would also load, which is wanted.

**Context.** A manifest glob keeps only paths with no segment that starts with a dot, so `.deprecated/` is out (`expandPackageGlob` in https://github.com/earendil-works/pi/blob/v1.10.0/packages/coding-agent/src/core/package-manager.ts). pi collects every `SKILL.md` file below a matched folder, so the root `.` would also take any other root folder or link that holds one, tracked or not; in a scratch copy of the root with a link to a skill folder of another repository, `.` offered 56 skills and `smith-*` offered 55. pi names a skill by the `name` of its front matter and keeps the first of two equal names with a warning (https://github.com/earendil-works/pi/blob/v1.10.0/packages/coding-agent/docs/skills.md); every `smith-*` folder has a `name` equal to its folder name. In a scratch agent folder the pattern gave 55 skills, once each, with no diagnostic; an added exclusion `!smith-*-local` kept a folder of that name out. A local folder is a skill its owner put there to be loaded, and the `skills` entry of the settings loads it today, so no exclusion is added.

**Decision drivers.** A new skill folder needs no manifest edit; `.deprecated/` stays out; no skill of another repository is offered; the manifest stays short.

**Considered options.**

- The pattern `smith-*`. Pro: follows the folders; the retired folder and other links do not match. Con: a folder `smith-«name»-local` in the checkout would load.
- Each folder listed. Pro: exact. Con: a hand edit per skill, the drift this change removes.
- The root `.` or a `skills/` folder. Pro: no pattern. Con: `.` takes every other root folder or link that holds a `SKILL.md`; a `skills/` folder would move every skill.

**Decision outcome.** Chosen option: `pi.skills` equals `["smith-*"]`.

**Consequences.** A skill added at the root loads once the checkout holds it, and a retired skill moved to `.deprecated/` leaves pi at once. A test keeps the pattern equal to the `smith-*/SKILL.md` files of the root and has pi's loader offer each once. A folder `smith-«name»-local` loads; it is not excluded.
