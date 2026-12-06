---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-silence-hash-writer — The writer of a hash pipeline reports nothing

In the context of `session_key`, which pipes its input into the first of four hash commands that works, facing a `printf: write error: Broken pipe` on standard error whenever the first command is absent, the decision is to send the errors of each `printf` to `/dev/null`, and against choosing the command with `command -v` first and against removing `set -o pipefail` from the library, to achieve a silent key function with the same keys, accepting that a failing `printf` is no longer shown.

**Context.** The four commands are tried in order with `||`. A missing command ends its pipeline before the writer writes, and a shell that does not die on `SIGPIPE` prints the write error. The status of the pipeline is already non-zero, which is what moves the function on to the next command.

**Decision drivers.** The key does not change; every hook that sources the library keeps `pipefail`; the smallest change.

**Considered options.**

- Redirect the writer's errors: add `2>/dev/null` to each `printf`. Pro: four small edits, the fallback order stays. Con: the writer's other errors are hidden too.
- Pick the command with `command -v` before piping. Pro: no pipe to a missing command. Con: a command that exists and fails still breaks the pipe, and the selection logic grows.
- Remove `set -o pipefail` from the library. Pro: the library stops changing the caller's options. Con: every hook that sources it changes behaviour, and the fallback to the next hash command relies on the pipeline status.

**Decision outcome.** Chosen option: redirect the writer's errors, because it removes the noise without changing a key, an option or the order of the commands.

**Consequences.** Standard error of the hooks stays free of this line on Linux. A `printf` that fails for another reason is not reported; the status of the pipeline still moves the function to the next hash command, and the last branch still reports that no hash command was found.
