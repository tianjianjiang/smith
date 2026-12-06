---
status: proposed
date: 2026-12-06
authors: ["Mike Tian-Jian Jiang a.k.a. Chiang, Tien Chien <4812544+tianjianjiang@users.noreply.github.com>"]
assisted-by: ["Claude:claude-sonnet-5-5"]
reviewers: []
supersedes: []
superseded-by: []
---

# 2026-12-06-count-set-aside — A counter tells the hooks how many files were renamed

In the context of `move_file_to_temp`, which renames a file to a `.set-aside.*` name when no temporary folder can be made and returns success, facing a report of `on-session-clear.sh` that calls such a file removed or consumed, the decision is to count the renames in `SET_ASIDE_COUNT` for the caller to read, and against a new return code and against making the rename fail, to achieve an honest report without changing any caller's control flow, accepting that the count is a shell variable that a call in a subshell does not update.

**Context.** Every caller treats success as "the file no longer answers to its name", which the rename satisfies and which a one-shot flag needs. The report is built after the sweeps, in the same shell.

**Decision drivers.** No caller changes its branch; the smallest change; no new file or setting.

**Considered options.**

- A counter variable: one line in the helper, one line per report. Pro: callers keep their `if` and `||`. Con: it is global state and counts only in the caller's shell.
- A distinct return code for the rename: Pro: no global state. Con: every `if move_file_to_temp` and `|| …` site must learn a second success value, and a caller that tests only for zero is silently wrong.
- Fail when the file was only renamed: Pro: callers already handle failure. Con: a one-shot flag would be reported as still present although it no longer answers to its name, and would be consumed again.

**Decision outcome.** Chosen option: the counter, because it adds the fact to the report and changes no caller's flow.

**Consequences.** `on-session-clear.sh` can say that files reported as removed or consumed were renamed to `.set-aside.*` and are still on disk. Other hooks may read the count later. The counter is not reset between calls within one hook run, which is the span a report covers.
