---
status: accepted
date: 2026-12-22
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Pi:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-22-mit-license — The repository is under the MIT License

In the context of a public repository that holds no license file, facing the default rule of copyright that gives readers no right to use or copy the skills, the decision is for the MIT License as a root `LICENSE` file, and against Apache-2.0 and against leaving the repository without a license, to achieve a short permissive license that GitHub detects and that matches what `README.md` and three skills already state, accepting that the license grants no express patent right.

**Context.** `gh repo view --json licenseInfo` gives null for the repository, and the root holds no `LICENSE`. `README.md` ("License") says MIT, and `smith-mode-plan/SKILL.md`, `smith-mode-plan-claude/SKILL.md` and `smith-sdlc/SKILL.md` carry `license: MIT` in their front matter; `smith-mode-plan-claude/LICENSE` already holds an MIT text for that one skill.

**Decision drivers.** Readers need a stated right to use and copy the files; the first release of the composite action needs a license to carry; the text should be one that GitHub detects without doubt; the license should agree with the statements that already exist.

**Considered options.**

- MIT License. Pro: short, permissive, detected by GitHub, equal to the existing statements. Con: no express patent grant.
- Apache-2.0. Pro: an express patent grant. Con: a longer text, a notice duty for changed files, and a different license from the existing statements.
- No license. Pro: nothing to maintain. Con: readers have no right to use the files, and the repository stays unlicensed while public.

**Decision outcome.** Chosen option: the MIT License, as the text of GitHub's license template with the year and the copyright holder filled in, in `LICENSE` at the repository root.

**Consequences.** Anyone may use, copy, change and distribute the files if the copyright and permission notice stay with them. GitHub reports the license as MIT after the merge. A later change to another license would need a new record that supersedes this one.
