# Spec: amend-shared.mjs core

> The why is in `intent.md`. The code is `smith-git/scripts/lib/amend-shared.mjs`; the tests are the
> unchanged `tests/smith-ctx-claude/scripts/amend-shared-commit-guard.sh` and the pi test of the extension named in
> `intent.md`.

## §verdict

**EARS**: When the module is given the command or call it judges, it shall
return `{ decision: "ask", reason }` or `null`.

**GWT**:
- Given `git commit --amend --no-edit` in a repository where two branches point at HEAD
- When `judgeAmend` runs with the working directory
- Then it returns `ask` whose reason names the other branch.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as
before the move.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/amend-shared-commit-guard.sh`, unchanged, and a capture of the hook on a fixed list of
  inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-git/scripts/lib/amend-shared.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR`
  and `CLAUDE_PROJECT_DIR`.

## 2026-12-17: the command names the repository

> The tests are `tests/smith-ctx-claude/scripts/amend-shared-commit-guard.sh`
> and `tests/smith-ctx-pi/scripts/amend-shared-commit-guard.sh`. The option
> reader is `repositoryOptions` in `smith-git/scripts/lib/git-command-tokenizer.mjs`.

### §named-repository

**EARS**: When the command gives `-C`, `--git-dir` or `--work-tree` before the
subcommand, the module shall judge the repository that git resolves from those
options, applied in the order given, and not the folder of the session.

**GWT**:
- Given a session folder with one branch, and `git -C «repository with two branches at HEAD» commit --amend --no-edit`
- When `judgeAmend` runs
- Then it returns `ask` whose reason names the other branch.

- Given a session folder with two branches at HEAD, and `git -C «repository with one branch» commit --amend --no-edit`
- When `judgeAmend` runs
- Then it returns `null`.

- Given `git -C alone -C ../shared commit --amend --no-edit` in the folder that holds both repositories
- When `judgeAmend` runs
- Then it judges `shared`, because each `-C` is relative to the one before.

- Given `git --git-dir=«shared»/.git --work-tree=«shared» commit --amend --no-edit` in another repository
- When `judgeAmend` runs
- Then it judges `shared`.

### §named-unreadable

**EARS**: If git cannot read the repository the options name, the module shall
return the `ask` that an unreadable state gets, with the text it has today.

**GWT**:
- Given `git -C «path that does not exist» commit --amend --no-edit`, and likewise a folder that is no repository
- When `judgeAmend` runs
- Then it returns `ask` whose reason says the check could not be made.

### §every-amend

**EARS**: Where one command holds several amends, the module shall judge each
with its own options and return the first `ask`.

**GWT**:
- Given `git -C «unshared» commit --amend && git -C «shared» commit --amend`
- When `judgeAmend` runs
- Then it returns `ask` whose reason names the shared repository's other branch.

### §wrapped

**EARS**: When `timeout` or `exec`, with their options, comes before `git`, the
module shall judge the amend as if `git` came first.

**GWT**:
- Given `timeout -s KILL 5 git commit --amend --no-edit` in a repository with two branches at HEAD
- When `judgeAmend` runs
- Then it returns `ask`.
