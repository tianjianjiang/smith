---
name: smith-validation
description: Whether a problem is real, hypothesis testing and root cause analysis. Use when debugging or analyzing a cause, before acting on a bug, a failing test or a review finding, and before reporting a claim as fact.
---

# Verification Techniques

**Scope:** Whether a problem is real, hypothesis testing, root cause analysis, and adversarial verification of findings
**Prerequisites:** @smith-guidance/SKILL.md

Pointers in this file need the smith-axiom skills; if one is not loaded, stop and ask the user.

**Foundation**: Based on PDSA's Study phase (Deming) and Popper's Falsification - understanding WHY something works or doesn't, not just IF it works.

**When to use**: Debugging, testing hypotheses, validating solutions, proving correctness, and verifying findings before reporting them.

## Real or Imagined

Before any work on a problem, decide whether it is real or imagined:

- A problem is real when at least one of these is true:
  - A person met it in real use.
  - The user asked for this problem to be handled.
  - A test or build from before the current work shows it.
  - It makes a change miss the definition of done that all changes share, or the change's own criteria.
- Any other problem is imagined, even when it is described correctly and would be severe. A review finding, a new test, an agent's own reasoning or a general request such as "Handle the review findings" does not make a problem real by itself.
- Work on a problem means looking for its cause or a solution, writing a test for it, trying to trigger it, or fixing it. Reading, and running existing tests, is not work on the problem. It is how to check a finding and how to decide.

Then act on the decision:

- Real: cite what makes it real, and go on without asking whether it is real.
- Imagined: do no work on it. In the final message, say that it is imagined and ask the user whether to handle it.
- Not true: when the check shows that a finding is wrong, say so. There is nothing to handle.

## Hypothesis Testing

### Strong Inference

Rapid progress through multiple competing hypotheses:

1. **Devise multiple hypotheses** - Not just one, but several alternatives
2. **Design crucial experiments** - Tests that exclude one or more hypotheses
3. **Execute experiments** - Run tests to eliminate hypotheses
4. **Iterate** - Refine remaining hypotheses, repeat

**Key insight**: Science advances fastest by actively trying to disprove hypotheses, not confirm them.

**For debugging**:

- Bug: "Login fails intermittently"
- H1: Session storage full
- H2: Race condition in token refresh
- H3: Network timeout on auth server
- Crucial test: Check if failures correlate with session count (tests H1)

### Falsification Principle (Popper)

A theory is scientific only if it can be proven false:

- Design tests that could disprove your hypothesis
- Seek evidence that contradicts, not confirms
- One counterexample disproves a universal claim

**Anti-pattern**: Only running tests you expect to pass
**Good practice**: Actively try to break your own code

**Falsify a workaround before presenting it as the solution**: when proposing a fix or workaround that depends on external system behavior (MCP/OAuth/API/CLI/feature support), first search the issue tracker for known failures of that exact mechanism. Never present an untested mechanism in a confident voice — say "unverified — checking now" and check.

## Adversarial Verification of Findings

The Falsification Principle above, applied to FINDINGS rather than to a
debugging hypothesis — for any investigation whose results will be reported as
fact: code, documents, external systems, history.

Two gates, not one. **Every** finding you report carries a locator. A
**skeptic pass** is only for findings that would cost something to get wrong:
one that contradicts a documented rule, one that drives an irreversible or
externally-visible action (a merge, push, deploy, ticket transition, message
send — reporting the finding itself is not one), or one you would not want to
be wrong about in front of whoever asked.

- **Name the disproof, then hunt it — for every finding you report.** Write
  down the specific observation that would kill the FINDING — the log line,
  file, or command output that, if it existed, would prove it wrong — then go
  looking for exactly that. It stays unproven until a search that should have
  surfaced the disproof comes back empty — not after a fixed number of passes.
- **Red-team what qualifies.** Hand a read-only skeptic subagent
  (`@smith-subagents` SKEPTIC role: contract pasted inline, blind per the
  `@smith-subagents` evaluator rule) the claim and its evidence; ask for a
  verdict of refuted / survived / insufficient evidence, plus the evidence
  that would have changed
  it. No skeptic available? Record "not run" and why, then conclude — never
  promote it silently.
- **Locator per claim.** Every claim carries a durable locator: a URL,
  `file:line`, commit, ticket, or a command whose output can be re-run (in a
  skill file a URL or a path only) —
  format per `@smith-research` Source Citation (external), `@smith-ctx`
  Information Retention (in-repo), `@smith-recon` (multi-source briefs). No
  locator means the claim is labelled unsourced, never asserted, and an
  unsourced claim is a gap to close before concluding (`@smith-guidance` close
  gaps).
- **Scale the machinery, not the floor.** A trivial lookup needs a locator, not
  a skeptic. Bias mechanics: `@smith-clarity` (Confirmation Bias, Premature
  Closure).

Source: Anthropic, "A harness for every task: dynamic workflows in Claude Code"
(https://claude.com/blog/a-harness-for-every-task-dynamic-workflows-in-claude-code)
— "For each spawned agent, run a separate spawned agent
to adversarially verify its output against a rubric or criteria", one of six
workflow patterns it lists. The post separately names self-preferential bias
("Claude's tendency to prefer its own results or findings, especially when
asked to verify or judge them against a rubric") among three failure modes that
isolated subagents combat. Aiming this pattern at that bias, and at your own
findings, is this skill's application — not a claim the post makes.

## Deviation Is Not Discovery

The failure this guards: a recorded decision gets violated unnoticed by a
later session, which then narrates the consequences as a dramatic new finding
("verdict overturned", "assumption disproven") — and the rewrite propagates
through checkpoints. No internal trigger catches this; the read below is
unconditional, not fired by suspicion.

- Before interpreting ANY surprising or anomalous result, read the topic's
  recorded memory/decision set FIRST — especially when your current
  explanation seems coherent.
- If a recorded decision covers the situation and was violated, report
  **"the main thread deviated from the recorded protocol"** (or "the
  subagent …") — never "X was discovered" /
  "the verdict is overturned". Wrong-input or wrong-protocol runs are
  **void measurements**: they support no claim about the system under test.
- Tripwire words in your own draft that MANDATE the read before publishing:
  "overturned", "exonerated", "contrary to what we thought", "it turns out
  the assumption was false", 「翻案」「平反」.
- A later checkpoint QUOTES the earlier recorded decision it builds on; it
  never paraphrases it into a new story.
- **Checkpoint hygiene**: writing a checkpoint triggers an artifact census —
  enumerate EVERY file the session created outside the repo (temp dirs,
  `/tmp`, `~/Downloads`); no importance judgment (judging "which matter"
  is the part that fails). A file that a later session needs follows
  `@smith-checkpoint/SKILL.md` "Files a later work thread relies on".
  A checkpoint may claim "persisted to X" only with a same-turn directory
  listing of X quoted; without it the claim is fiction. Known gap: a session
  that ends abruptly without a checkpoint remains exposed — a Stop/PreCompact
  hook that scans the transcript for writes under volatile prefixes and lists
  them before exit would close it; until then, checkpoint early when
  artifacts accumulate.
- **A missing signal is never a passing one.** "No findings", an empty
  result, a silent tool, a fast acknowledgement or a failed lookup may mean
  the check never ran: confirm it ran, else record "not run", never "clean".
  An empty search is ambiguous between "absent" and "query broken": run,
  alongside it, a control query known to return hits through the same
  pipeline. A negative reported without one is a claim about your query,
  not about the world.
- **A queued decision carries its full conditions**, as listed under "A
  decision carries its full conditions" in @smith-guidance/SKILL.md.
  Can't write those down → not ready to queue.
- **Show the enumeration, not a count**: a count or "N open items" is a
  DERIVED value, and model-made tallies are unreliable. Present the items
  themselves, listed by a script from the primary source, or cite that
  script's output, in the session that presents them; never state a
  tallied count. A number stays only as a measured or documented value with
  its source beside it. A mismatch between any earlier count and the
  enumeration is a finding, never silently papered over.
- **Re-derive every re-presented option from current state**: an option that
  only made sense under conditions that no longer hold must be withdrawn by
  you, not left for the user to shoot down.
- **Check every conjunct of the requirement AS STATED BY ITS AUTHOR** — not
  as reworded by your progress report. One unmet conjunct → the requirement
  is open. Watch the substitution tell: renaming the requirement after the
  part your last action satisfied. A snapshot is not version control:
  ongoing edit-work needs history, not a one-time copy of its start state.
- **Every proposed action traces to an open requirement.** After a
  correction, re-derive from scratch — "this work was already under way"
  is not a requirement; if the motivating question is answered, the
  follow-up dissolved with it. Fabricated work manufactures real risks.

## Bugfix Discipline: Trace the Real Path, Reproduce First

**Before writing ANY bugfix:**
1. **Trace the real execution path** — from the failing input, follow the
   source to the EXACT branch that input actually takes. Read the code;
   follow the return/artifact types. A symptom (error string, stack frame)
   names a place, not the branch. Don't pattern-match a fix (often "reuse
   this existing helper") from the symptom alone. Never assume the error
   path — the input may take a *success* branch instead (e.g. a function
   returns an empty *success* artifact, not an error).
2. **Reproduce with the real input** — run the actual failing case and observe
   the failure before touching code. Static reading is a hypothesis, not a
   diagnosis.
3. **Put the fix on the branch the real input hits** — confirm by re-running
   the repro that it now passes.

**The test-masking trap**: a fix placed in a branch the real
input never enters, paired with a unit test that *mocks an input* to force that
branch → green test, live bug. The test fit the fix instead of reproducing the
bug. Guard both ends: `@smith-tests/SKILL.md` (never mock the branch/unit under
test; reproduce the bug as a failing test first) and `@smith-subagents/SKILL.md`
(audit the execution path of a delegated diff, not just its style).

**Fix where the bad state is made, not where it is read.** When a
consumer receives bad, duplicated or inconsistent input, carry the step 1
trace back to the producer that created it, ask why it did, and put the
step 3 fix there. Teaching the consumer to tolerate the input gives it
decisions it never had to make, and each one is a new way to fail.
Tolerate in the consumer only when the producer is outside your control,
and say so. A sign you are at the wrong end: every review round finds a
new edge case in your fix.

## Anti-Workaround Policy

- Only add `# noqa`, `// NOLINT`, or similar inline suppressions when the
  exception criteria below are met
- Only increase timeouts after diagnosing root cause
- Remove the actual dead code rather than merely using a `_` prefix to
  suppress unused-variable warnings
- Only disable warnings with documented justification

**When lint or test failures occur:**
1. Apply 5 Whys to find root cause first
2. Fix the underlying issue, not the symptom
3. Suppressions allowed ONLY when all criteria are met:
   - **Reason** (at least one):
     - External library false positive (document which)
     - Verified false positive (document why)
     - Explicit user approval (cite the approval)
   - **Mechanism**: prefer tool config (ruff.toml, .flake8)
     for repo-wide patterns; inline comments only for
     isolated cases with reason on the same line

**Timeout changes require:**
- Profiling evidence showing actual duration
- Diagnosis of why the operation is slow
- User approval before increasing

## Root Cause Analysis

### 5 Whys (Toyota)

Root cause analysis through iterative questioning:

1. State the problem
2. Ask "Why did this happen?"
3. Repeat for each answer (typically 5 times)
4. Stop when you reach an actionable root cause

**Example**:

- Bug: Users logged out unexpectedly
- Why? Session expired
- Why? Token refresh failed
- Why? Refresh endpoint returned 401
- Why? Clock skew between servers
- Root cause: NTP not configured on auth server

**Caution**: Don't stop at symptoms. "Why?" should reach systemic causes.

## Advanced Techniques

See `references/TECHNIQUES.md` for:
- Explanation techniques (Rubber Duck, Feynman)
- Systematic isolation (Delta Debugging, TRAFFIC)
- Version control debugging (Git Bisect)
- Coverage-based localization (SBFL)

## Before You Finish

**When debugging or validating:**
1. Use Strong Inference: devise multiple hypotheses before testing
2. Apply 5 Whys to find root cause, not symptoms
3. Use Git Bisect for regressions (binary search ~7 commits for 100-commit range)
4. Run tests with coverage; inspect code paths common to failures
5. Bugfix? Trace to the real branch and reproduce real input BEFORE fixing
6. Surprising result? Check the topic's recorded decisions FIRST — deviation
   is reported as deviation, not discovery
7. Checkpoint written? Artifact census done; every "persisted" claim carries
   its same-turn listing
8. Reporting something absent, clean or done? Confirm the check ran (a
   control query for a search); else record "not run", never "clean"

## Claude Code Plugin Integration

**When pr-review-toolkit is available:**

- **silent-failure-hunter agent**: Detects silent failures, inadequate error handling
- Analyzes catch blocks, fallback behavior, missing logging
- Trigger: "Check for silent failures" or use Agent tool

## Debugging Loop

One round is hypothesis → test → eliminate; its objective specification is `@smith-axiom-objective/SKILL.md#objective-specification-v0.2.0-sha256-e4b3cd687912862424578d7c4c08d5fee67187a1f1bbfd223eab139554cf9aca` and its stopping rule `@smith-axiom-objective/SKILL.md#stopping-rule-v0.3.0-sha256-27f71975fd665a3e76227160550cc5e26fa693ce8832a93f1c78e220d9071fe7`; its own criterion is that the root cause is found.

## Related

- @smith-guidance/SKILL.md - Anti-sycophancy, safety rules, making changes
- `@smith-analysis/SKILL.md` - Reasoning patterns, problem decomposition
- `@smith-clarity/SKILL.md` - Cognitive guards, logic fallacies, confirmation bias, premature closure
- `@smith-tests/SKILL.md` - Reproduce-first; never mock the branch under test
- `@smith-subagents/SKILL.md` - Audit a delegated diff's execution path; read-only skeptic role
- `@smith-research/SKILL.md` - Source-citation format for evidence per claim
- `@smith-recon/SKILL.md` - Multi-source briefs, cross-verification
