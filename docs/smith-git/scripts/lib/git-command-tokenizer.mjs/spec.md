# Spec: git-command-tokenizer.mjs wrappers and global options

> The why is in `intent.md`. The code is `smith-git/scripts/lib/git-command-tokenizer.mjs`;
> the test is `tests/smith-git/scripts/lib/git-command-tokenizer.sh`. The guards
> that use it are proved by their own tests, named in the specs listed in `intent.md`.

## §timeout-exec

**EARS**: When a segment starts with `timeout` or `gtimeout`, `unwrappedCommandSegments`
shall skip its options (`-s` and `-k`, with their long forms, take a value) and
its duration, and when it starts with `exec`, skip its options (`-a` takes a
value), and return the command behind them.

**GWT**:
- Given `timeout -s KILL 5 git branch x`, `timeout --signal=KILL --foreground -k 1 5 git branch x`, `gtimeout 30 git branch x`, `exec -a name git branch x`, or `nice -n 5 timeout 5 env X=1 git branch x`
- When `unwrappedCommandSegments` reads it
- Then it returns `[["git","branch","x"]]`.

- Given `timeout 5` with no command behind the duration
- When `unwrappedCommandSegments` reads it
- Then it returns `[["timeout","5"]]`.

## §sudo-flags

**EARS**: When a segment starts with `sudo`, `unwrappedCommandSegments` shall skip
the value of each of its value-taking options, among them `--other-user`, `-r`,
`--role`, `-t` and `--type`.

**GWT**:
- Given `timeout 5 sudo --other-user bob --role r --type t echo x`, or `sudo -r admin -t admin_t echo x`
- When `unwrappedCommandSegments` reads it
- Then it returns `[["echo","x"]]`.

## §global-options

**EARS**: The module shall give, for the tokens of a git command, the global
options that come before the subcommand, the subcommand and its arguments
(`gitInvocation`), and, for those options, the ones that select a repository,
in order (`repositoryOptions`: `-C`, `--git-dir` and `--work-tree`, each with its value).

**GWT**:
- Given `git -C /a -c x=y --git-dir=/g commit --amend`
- When `gitInvocation` reads its tokens
- Then it returns the globals `-C /a -c x=y --git-dir=/g`, the subcommand `commit` and the arguments `--amend`.

- Given the globals `-C /a -c x=y --no-pager --git-dir=/g --work-tree /w -C b`
- When `repositoryOptions` reads them
- Then it returns `-C /a --git-dir=/g --work-tree /w -C b`, in that order.

## §unchanged

**EARS**: The module shall return what it returned before for every input that
holds no `timeout`, `gtimeout` or `exec` word at the start of a command, and
`gitSubcommandArguments` shall return the same shape as before.

**GWT**:
- Given the assertions of `tests/smith-git/scripts/lib/git-command-tokenizer.sh` that were there before this change
- When the test runs
- Then each still passes.

## §callers

**EARS**: Each file that imports `unwrappedCommandSegments` shall give the same
verdict as before for every command that holds no `timeout` or `exec` wrapper.

**GWT**:
- Given the tests of those files, named in `plan.md`
- When they run after the change
- Then each prints `PASS`.
