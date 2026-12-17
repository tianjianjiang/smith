---
name: smith-subagents
description: Subagent spawning and return discipline. Use when about to spawn a subagent, delegate an investigation, or act on a subagent's report.
---

# Subagent Discipline

**Scope:** Spawning, scoping, and consuming subagents and workflow
orchestration; what tools to grant and how to trust returns
**Prerequisites:** @smith-guidance/SKILL.md,
`@smith-illocution/SKILL.md` (in-band progress),
@smith-ctx/SKILL.md (delegation, context isolation)

## CRITICAL: Spawn Narrow, Trust Nothing

- Spawn READ-ONLY by default. Grant write/side-effecting tools only for a
  bounded edit you have explicitly described in the prompt.
- A subagent RETURNS findings; the main thread decides and acts. Investigators
  report `file:line` facts, not fixes.
- Treat every return as a CLAIM, not ground truth. Reconcile against live
  state before acting on it.
- A subagent that is not a fork (a copy of the main session) starts without
  the main session's conversation and the skills the main session invoked; which
  instruction files, memories, skills and tools it gets depends on the
  platform and its definition, so check before relying on them.
- On top of the inline contract below, name in the prompt the skills most
  relevant to the task and have the subagent invoke them and list the ones
  it invoked. Inline the rules instead when no skill fits, and re-run with
  them inline when a named skill was not invoked.
- Restate a subagent's key findings in your own message — a reader (and
  any classifier watching the session) sees only your text, never the
  subagent's return.
- Grant investigator/locator roles read-only tools; reserve write, commit,
  push, or external-API tools for a named editor role.
- Keep mutation of shared artifacts (PR title/body, issue, remote branch,
  tracked file) as the main thread's call — a subagent may report on them but
  not apply the change itself.
- Re-read the current state of anything a subagent described before acting on
  its summary.
- Assume a subagent has NOT seen your conventions unless the prompt or its
  platform passed them — don't assume it follows them because you do.
- For a delegated diff, audit the EXECUTION PATH rather than approving on
  style/quality alone: does the fix run on the real failing input? (the
  test-masking trap: a delegated workflow's clean-looking diff fixed a dead
  branch. See `@smith-validation/SKILL.md` Bugfix Discipline.)

## Spawning: scope and tools

- One concern per subagent. A locator finds; an editor changes one bounded
  thing; a reviewer critiques. Don't fuse roles.
- A SKEPTIC role tries to REFUTE a finding under test — most often your own,
  sometimes another agent's. Read-only tools like any reviewer; it is an
  evaluator (below), and the verdict to ask it for is in
  `@smith-validation` Adversarial Verification.
- An evaluator (reviewer, skeptic, grader) is blind: a new subagent, never a
  fork, given only its object and the criteria. Its object is the artifact
  with its stated intent (the PR description or a one-line goal, stripped of
  review verdicts), or for a skeptic the finding and its evidence. The
  prompt itself forbids reading any other judgment of that object (other
  evaluators' findings, earlier rounds, the reasoning behind a finding)
  wherever it is stored, and asks for the sources read. Re-run, as a new
  blind subagent, any evaluator that saw another judgment of its object,
  and report any evaluator the main thread could not keep blind (a tool
  that writes its own prompts or reads its own threads).
- Parallelize INDEPENDENT subagents in a single message (multiple tool calls).
  Serialize only when one's input depends on another's output.
- Match the tool grant to the role: read-only tools for investigation;
  add file-editing tools only for an editor with a named target.
- Parallel file-mutating subagents need isolation — see
  `@smith-worktree/SKILL.md`. Read-only fan-out does not.
- When the task may need the user, the spawn prompt tells the subagent to
  stop at that step and return naming the page or resource.

## Multi-Round Review Discipline

For review tool spawning in iterative convergence loops: see
`@smith-review/SKILL.md` § Full automated pass "Effort level in iterative
reviews" and "One instance per tool per round" — that section is canonical
(owns the loop) and names the tools. Summary: low effort, exactly one
instance per tool per round (tools internally parallelize).

## Contract template: paste inline when spawning

The rules above are principles a subagent might not load. Drop this
canonical block into an investigative prompt instead of re-deriving the
contract each spawn (re-deriving it is a top cause of subagents that mutate
shared state or return plans instead of findings):

> READ-ONLY investigation. Return FINDINGS ONLY — do NOT edit, write, commit,
> push, or call any mutating / external-write tool. Report `file:line` facts and
> quoted evidence, not fixes or actions taken. If a step seems to need a
> mutation, describe it for the main thread instead of doing it. Restate the
> exact values you observed; do not summarize them away.
> Never put the user's email address, name, or any other personal identifier
> into a tool call, URL, header, or payload, and never read one from git
> config or the environment. If a service requires one, skip that service and
> say so in your report.

After pasting the contract above, name the skills to invoke or add the
task's conventions inline (see "CRITICAL: Spawn Narrow, Trust Nothing").

For a bounded EDITOR role the contract inverts: name the ONE artifact it may
change and the single tool granted, and state that everything else stays
read-only. The closing personal-data sentence does not invert: paste it into
every prompt, an editor's and an exempt type's included, or the guard blocks
the spawn. Open a line of an editor prompt with the words `EDITOR ROLE`, in
capitals: that is how the guard below is told this spawn is the inverted case
rather than a missing contract. Leading list, heading or emphasis markup is
fine; the words must begin the line, the match is case-sensitive, and a
`>`-quoted line does not count. It is a DECLARATION, not a content check —
any line beginning with those words claims the exemption, including one that
goes on to disclaim it — so never paste an example of the declaration into
an ordinary investigative prompt. A mid-line mention is safe.

**Enforced deterministically, because documenting it did not hold.**
`smith-ctx-claude/scripts/subagent-contract-guard.mjs` (PreToolUse, matcher
`Agent|Task`) blocks a spawn whose prompt does not carry the block above, and
prints that block in the refusal so pasting it is the cheapest way forward.
What it prints is read from the installed copy of THIS section at run time;
what it enforces is the constant `REQUIRED_CONTRACT` described below, and when
the two differ it skips the read-only check and records the spawn as unchecked.
Exempt are subagent types that bring their own definition: plugin-namespaced
types (`plugin:agent`), and the built-in helpers named in
`smith-ctx-claude/subagent-contract-config.json`. Being read-only is NOT the
criterion and never was — `Explore` and `Plan` hold Bash and write-capable
`mcp__` tools, and are not exempt. An exemption, like the editor declaration
and the per-checkout opt-out, waives the read-only clauses only. The prompt
passed in the spawn is still yours, so the personal-data sentence is required
in every one. A second guard,
`smith-ctx-claude/scripts/personal-data-guard.mjs`, blocks a tool call that
spells out one of the user's protected strings; the rest of the sentence is
instruction only. The guard does not see an agent the `Workflow` tool
spawns: paste the block into every `agent()` prompt of a `Workflow` script.
See `smith-ctx-claude/references/HOOKS.md`.

**Editing this section is a code change.** The required contract text is
hardcoded in `smith-ctx-claude/scripts/lib/contract-template.mjs` as
`REQUIRED_CONTRACT`, whose closing sentence is the separate constant
`PERSONAL_DATA_SENTENCE` that every spawn is checked against. Changing the
blockquote above requires updating those constants in sync. The guard
extracts the full blockquote for display in refusals, but enforces only
against the hardcoded text.
`tests/smith-ctx-claude/scripts/subagent-contract-guard.sh` asserts the
extracted blockquote still matches the enforced constant, so run it after any
edit here; that assertion is the deliberate second copy, and it exists to make
a mis-edit fail loudly instead of silently narrowing what is enforced.

Every spawn the guard sees is also appended to a per-checkout, per-branch
ledger, so `/smith-preflight` reads what actually happened instead of attesting
it from a session history that `/clear` erases. A spawn allowed WITHOUT being
checked is recorded as such and fails that check rather than passing quietly.

## Returns: findings, not actions

- The deliverable is DATA the main thread can act on: paths, line numbers,
  quoted evidence, a verdict. Not a side effect already taken.
- A subagent that "helpfully" edits a PR, commits, or writes external content
  has exceeded its mandate — even if asked to investigate. Scope the prompt to
  forbid this when the risk exists.
- Verify-from-source applies to returns too: if a subagent asserts a label or
  mechanism, confirm against the actual file/doc before you rely on it (see
  @smith-guidance/SKILL.md Communication Standards).
- For a delegated fix/diff, audit the execution path — trace that the change
  runs on the real failing input — not just its style or quality.
- Reviewers may legitimately DISAGREE, and a vote count ranks severity
  without settling truth: check a dissenting finding's evidence yourself
  before downgrading it. Where a tool sets a corroboration threshold
  (`@smith-gh-pr` sets one for `pr-review-toolkit`), read it as triage, not
  a verdict.
- A return that names a step only the user can complete is handed off to
  the user.

## Delivery: a written report is not a delivered one

- Tell the subagent IN the spawn prompt how the platform expects its report
  delivered; a report that never reached the main thread was not delivered.
- Treat a subagent going idle as "ready to be asked", never as "clean".
  Silence is a missing signal, not a passing one (`@smith-validation`).
- A summary can echo an earlier report and show a verdict already fixed.
  Re-read the report itself; never trust the summary line.

## Reconcile vs live state

- Between spawn and return, the world can change: a PR gets retitled, a file
  gets edited, a branch moves. The subagent's snapshot is already stale.
- After an amended commit, spawn a new evaluator instead of re-pointing a
  running one: it still holds what it read and judged before the amend.
- Before mutating a shared artifact a subagent reported on, RE-READ its current
  state and merge — never overwrite from the subagent's snapshot.
- A write from a stale read discards any intervening change (a PR title
  edited meanwhile, for example). Reconcile first, then write.

## Related

- @smith-guidance/SKILL.md - Verify-from-source
- `@smith-illocution/SKILL.md` - In-band progress
- @smith-ctx/SKILL.md - Context isolation: keep findings, discard the noise
- `@smith-skills/SKILL.md` - Skill loading; what a subagent starts without
- `@smith-worktree/SKILL.md` - Isolate parallel file-mutating subagents
- `@smith-validation/SKILL.md` - Audit a delegated diff's execution path; adversarial verification of findings

## Before You Finish

**Before spawning:**
1. Pick ONE concern; grant read-only tools unless it is a named bounded edit
2. Name the skills to invoke; inline the rules when none fits or loads
3. State the expected return shape; forbid side effects if risky
4. Evaluator? Blind: its object and criteria, no other judgment
5. May need the user? Prompt: stop there, return where

**On return:**
1. Treat it as a claim — re-read live state for anything it will mutate
2. Restate the key findings in your own message
3. Decide and act from the main thread; don't rubber-stamp the summary
4. Delegated fix? Audit the execution path (real input?), not just style
5. Step only the user can complete? Hand off to the user
