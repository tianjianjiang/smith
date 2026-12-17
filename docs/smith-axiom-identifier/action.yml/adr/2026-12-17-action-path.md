---
status: accepted
date: 2026-12-17
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-17-action-path — The action lives at smith-axiom-identifier/action.yml

In the context of a composite action that runs `smith-axiom-identifier/scripts/verify-anchors.sh` for other repositories, facing the need for a path that a consumer writes after the repository name, the decision is `smith-axiom-identifier/action.yml`, consumed as `tianjianjiang/smith/smith-axiom-identifier@«ref»`, and against a path under `.github/`, to achieve a path that follows the repository's mirrored layout and a script one directory below the action's own path, accepting that a skill folder holds a file that is not part of the skill.

**Context.** GitHub allows `{owner}/{repo}/{path}@{ref}` for an action in a subdirectory (workflow-syntax, "Using a public action in a subdirectory"). In a composite action, `$GITHUB_ACTION_PATH` is the folder of the action's `action.yml` (contexts, `github.action_path`). The repository names a subject's documents and tests by mirroring the subject's path under `docs/` and `tests/`.

**Decision drivers.** No path invented where a mirrored one exists; the action runs the script of its own version without copying it; the least change.

**Considered options.**

- `smith-axiom-identifier/action.yml`. Pro: beside the script it runs, so `$GITHUB_ACTION_PATH/scripts/verify-anchors.sh` is the script of the same commit; the repository's layout gives it. Con: `smith-axiom-identifier/` is a skill folder and the file is not part of the skill.
- `.github/actions/verify-anchors/action.yml`. Pro: a conventional place for local actions. Con: a path that no document of the repository names, and the script sits two levels away from the action's folder.
- The repository root `action.yml`. Con: the consumer's reference names no subject, and a root action invites a second one at the same place.

**Decision outcome.** Chosen option: `smith-axiom-identifier/action.yml`. The docs of the action are at `docs/smith-axiom-identifier/action.yml/`.

**Consequences.** A later action of another skill gets its own `action.yml` in that skill's folder. A consumer pins by a ref of the whole repository, so the action's version is the repository's.
