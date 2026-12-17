# Spec: branch-rename.mjs core

> The why is in `intent.md`. The code is `smith-git/scripts/lib/branch-rename.mjs`; the tests are the
> unchanged `tests/smith-ctx-claude/scripts/branch-rename-open-pr.sh` and the pi test of the extension named in
> `intent.md`.

## §verdict

**EARS**: When the module is given the command or call it judges, it shall
return `{ decision: "deny", reason, summary }`, `{ decision: "ask", reason }` when the state cannot be verified, or `null`.

**GWT**:
- Given `git branch -m feat/new-name` in a repository whose `gh` answers with an open pull request
- When `judgeBranchRename` runs with the working directory
- Then it returns `deny` whose reason says the rename would CLOSE the pull request.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as
before the move.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/branch-rename-open-pr.sh`, unchanged, and a capture of the hook on a fixed list of
  inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-git/scripts/lib/branch-rename.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR`
  and `CLAUDE_PROJECT_DIR`.

## 2026-12-17: a rename behind a wrapper, and in the named repository

> The tests are `tests/smith-ctx-claude/scripts/branch-rename-open-pr.sh` and
> `tests/smith-ctx-pi/scripts/branch-rename-open-pr.sh`. The readers are
> `unwrappedCommandSegments`, `gitInvocation` and `repositoryOptions` in
> `smith-git/scripts/lib/git-command-tokenizer.mjs`.

### §wrapped

**EARS**: When a wrapper that the tokenizer looks through comes before `git`,
the module shall judge the rename as if `git` came first.

**GWT**:
- Given `timeout -s KILL 5 git branch -m old new` and an open pull request for `old`
- When `judgeBranchRename` runs
- Then it returns `deny`; the same for `env X=1`, `exec`, `nice -n 5 nohup` and `/usr/bin/git`.

### §named-repository

**EARS**: When the command gives `-C`, `--git-dir` or `--work-tree` before
`branch`, the module shall read the current branch with those options, and shall
look for open pull requests in the repository that git resolves from `-C` and
`--git-dir` alone: its top level, or, when `--git-dir` is given, its git folder.
`--work-tree` never moves the lookup, because it changes the files a command
acts on and not the repository.

**GWT**:
- Given a session folder with no open pull request, and `git -C «repository with an open pull request» branch -m new`
- When `judgeBranchRename` runs
- Then it returns `deny`.

- Given a session folder with an open pull request, and `git -C «repository without one» branch -m new`
- When `judgeBranchRename` runs
- Then it returns `null`.

- Given `git -C a -C ../b branch -m new`
- When `judgeBranchRename` runs
- Then it judges `b`, because each `-C` is relative to the one before.

- Given a session folder with an open pull request, and `git --work-tree=«another folder» branch -m new`
- When `judgeBranchRename` runs
- Then it returns `deny`, because the lookup stays in the session's repository.

- Given a session folder without one, and `git --git-dir=«git folder of a repository with an open pull request» branch -m new`
- When `judgeBranchRename` runs
- Then it returns `deny`.

### §raw-and-unwrapped

**EARS**: The module shall judge the branch commands found in the command as typed
(`commandSegments`) and those found behind wrappers (`unwrappedCommandSegments`),
and shall act when either finds a rename.

**GWT**:
- Given any command that `origin/main` judged as a rename of a branch with an open pull request, or as unverifiable
- When `judgeBranchRename` runs
- Then it returns the same decision.

### §named-unreadable

**EARS**: If git cannot resolve the repository or its top level, the module
shall return the `ask` that an unverifiable state gets, with the text it has today.

**GWT**:
- Given `git -C «path that does not exist» branch -m new`, and likewise a folder that is no repository
- When `judgeBranchRename` runs
- Then it returns `ask`.
