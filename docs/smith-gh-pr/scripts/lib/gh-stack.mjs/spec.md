# Spec: gh-stack.mjs core

> The why is in `intent.md`. The code is `smith-gh-pr/scripts/lib/gh-stack.mjs`; the tests are the
> unchanged `tests/smith-ctx-claude/scripts/gh-stack-guard.sh` and the pi test of the extension named in
> `intent.md`.

## §verdict

**EARS**: When the module is given the command or call it judges, it shall
return `{ decision: "ask", reason }` for a hand-rolled rebase, `{ decision: "advise", message }` for a non-default `--base`, or `null`.

**GWT**:
- Given `git rebase --onto main feat/a feat/b` while `gh extension list` names `gh-stack`
- When `judgeStackCommand` runs with the working directory
- Then it returns `ask` whose reason says the command hand-rolls a stacked-PR rebase.

## §claude-unchanged

**EARS**: The Claude Code hook shall give the same output for every input as
before the move.

**GWT**:
- Given `tests/smith-ctx-claude/scripts/gh-stack-guard.sh`, unchanged, and a capture of the hook on a fixed list of
  inputs taken before the move
- When both run against the adapter
- Then the test prints `PASS` and the capture is identical.

## §no-harness

**EARS**: The module shall name no Claude Code file, folder or variable.

**GWT**:
- Given `smith-gh-pr/scripts/lib/gh-stack.mjs`
- When the pi test reads it
- Then it holds none of `smith-ctx-claude`, `.claude`, `CLAUDE_CONFIG_DIR`
  and `CLAUDE_PROJECT_DIR`.

## 2026-12-17: a command behind a wrapper

> The tests are `tests/smith-ctx-claude/scripts/gh-stack-guard.sh` and
> `tests/smith-ctx-pi/scripts/gh-stack-guard.sh`. The reader is
> `unwrappedCommandSegments` in `smith-git/scripts/lib/git-command-tokenizer.mjs`.

### §wrapped

**EARS**: When a wrapper that the tokenizer looks through comes before `git` or
`gh`, the module shall judge the command as if `git` or `gh` came first.

**GWT**:
- Given `timeout 30 git rebase --onto origin/main feat/parent feat/child` and the native extension installed
- When `judgeStackCommand` runs
- Then it returns `ask`; the same for `exec`, `nice -n 5 env X=1`, a qualified path to `git`, and a raw-SHA `--force-with-lease` push.

- Given `timeout 30 gh pr create --base feature-x` and the native extension installed
- When `judgeStackCommand` runs
- Then it returns `advise`.

### §raw-and-unwrapped

**EARS**: The module shall judge the command as typed (`commandSegments`) and
behind wrappers (`unwrappedCommandSegments`), and shall act when either says to
ask or advise, so that no decision of `origin/main` is lost.

**GWT**:
- Given `sh -c 'cp notes "$1"' _ .git/gh-stack`, or `sh -c 'printf x' > .git/gh-stack`, or nine `eval` words before `cp x .git/gh-stack`, and the native extension installed
- When `judgeStackCommand` runs
- Then it returns `ask`, as at `origin/main`.

### §wrapped-spared

**EARS**: The module shall not ask or advise on a wrapped command that it spares when bare.

**GWT**:
- Given `timeout 30 git rebase origin/main`, and `timeout 30 gh pr create --base main`
- When `judgeStackCommand` runs
- Then it returns `null`.
