# Plan: correct the Stop hook text (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-ctx-claude/SKILL.md`: step 4 of "When stop hook triggers". Today
  it says the label, plan path and body path come "from the hook's invoke
  directive". The stop block reason built in
  `smith-ctx-claude/scripts/enforce-clear.sh` (the `REASON` text) gives
  neither the label nor the plan path; only the later notice that a
  checkpoint is written names the label. The new step says the label and
  plan path are chosen by the rules of `@smith-checkpoint`. The state table
  stays the authority on hook states:
  `docs/smith-ctx-claude/scripts/enforce-clear.sh/spec.md` "Stop hook
  states", already pointed to by the skill.
- `smith-ctx-claude/evals/skill-trigger/smith-checkpoint.json`: the one
  query that says the stop hook "handed me a label and a plan path"; the
  new wording keeps "stop hook" and asks the agent to work out the label
  and plan path.
- `docs/smith-ctx-claude/`: these documents.

No ADR: the change holds no decision that outlives it.

## Order of work

1. `docs(smith-ctx-claude): add intent, spec and plan for Stop hook text`.
2. `docs(smith-ctx-claude): say the agent derives the checkpoint label`:
   the two edits.

## Risks

- The reworded query has a new prompt hash, so the entry
  `smith-checkpoint/trigger/5` of the recorded runs under
  `smith-ctx-claude/references/instruction-enforcement/skill-trigger/`
  (`before.jsonl`, `after.jsonl`, `opus-5-5.jsonl`) no longer matches it.
  Those files are not edited; a later eval run records a new baseline.
- The reworded query may lose its trigger; it keeps "stop hook",
  "durable facts", "body file", "save" and "reload block".

## Proof

Run from the repository root. Each "at `origin/main`" result is the same
command on the two files before the change.

1. `grep -c 'invoke directive' smith-ctx-claude/SKILL.md` prints `0`
   (at `origin/main`: `1`).
2. `grep -A3 '^4\. Invoke /smith-checkpoint' smith-ctx-claude/SKILL.md | grep -c '@smith-checkpoint'`
   prints `1` (at `origin/main`: `0`).
3. `grep -c 'enforce-clear.sh/spec.md` "Stop hook states"' smith-ctx-claude/SKILL.md`
   prints `1`, before and after.
4. `grep -c 'handed me a label' smith-ctx-claude/evals/skill-trigger/smith-checkpoint.json`
   prints `0` (at `origin/main`: `1`).
5. `grep -c 'stop hook' smith-ctx-claude/evals/skill-trigger/smith-checkpoint.json`
   prints `1`, before and after.
6. `python3 -c "import json;json.load(open('smith-ctx-claude/evals/skill-trigger/smith-checkpoint.json'))"`
   exits 0.
7. `sh tools/test/run.sh` (tests reached by changes
   since `origin/main`) prints `ALL PASS` and exits 0.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-13: correction of the always-loaded list

`smith-ctx-claude/skill-gate.json` lists `smith-axiom-identifier`, `smith-axiom-objective` and `smith-removal` under `alwaysLoaded`, as `AGENTS.md` lists them; `tests/smith-ctx-claude/scripts/lib/skills-invoked.sh` carries the case.

## 2026-12-15: Claude Code-only content from AGENTS.md

Files that change: `smith-ctx-claude/REFERENCE.md` only. Order of work, risks
and Proof commands are those of the section of `docs/AGENTS.md/plan.md` dated
2026-12-15, which carries the same change. The definition of done above
applies unchanged.

## 2026-12-15: who executes a reset in Claude Code

Files that change: `smith-ctx-claude/SKILL.md`, one paragraph outside "Stop
Hook (60%)". Order of work, risks, Proof and definition of done are those of
the section of `docs/smith-ctx/plan.md` dated 2026-12-15, which carries the
same change.

## 2026-12-17 — Interactive-authentication constraint

### Files that change

- `smith-ctx-claude/REFERENCE.md`: one paragraph in "Agent Dispatch Protocol".
- `docs/smith-ctx-claude/`: these documents.

### Order of work

1. `docs(smith-ctx-claude): intent, spec, plan for interactive-auth constraint`
2. The skill change, together with the other skills of this package.

### Risks

- None specific; the paragraph states a platform fact.

### Proof

11. `git grep -c 'Reaching the User' -- smith-ctx-claude/REFERENCE.md && git grep -c 'AskUserQuestion' -- smith-ctx-claude/REFERENCE.md`
    Expected: at least 1 each.

### Definition of done

Per `smith-dev`, `smith-preflight` and `smith-review`.

## 2026-10-02: moved from `smith-ctx-claude/references/instruction-enforcement/plan.md`

### Plan: instruction enforcement (from intent.md 2026-10-02)

> How the seven requirements of `spec.md` are made to hold. Where this plan
> and `spec.md` disagree, `spec.md` wins and this file is corrected in the
> same commit.

One principle decides where each rule lives. A rule that must hold every
time and that a program can decide goes into a hook. A rule that must hold
every time and needs judgement goes to a model-judged check at the moment it
applies, and only after that check has passed a replay of recorded turns. A
procedure for one kind of task stays a skill. Anything true only at a point
in time lives in a commit message, a pull request or a document under
`references/`.

#### Files that change

New, in this repository:

- `smith-ctx-claude/scripts/skill-lint.mjs` and its test: checks every
  `SKILL.md` for valid frontmatter, a description that says when to use the
  skill, and the absence of calendar dates, work status, incident accounts,
  and pull-request, issue, commit and ticket references
  (§skill-file-holds-no-point-in-time-content).
- `smith-ctx-claude/scripts/skill-trigger-eval.mjs` and its test, with the
  prompt sets under `evals/«skill»/SKILL.md/skill-trigger.json` (one file per
  skill, ten prompts that should trigger it and ten near misses that should
  not): runs each prompt through a headless session that lists only the 48
  skills, from their frontmatter at a git ref or in the working tree, and
  the built-in ones, and
  records which skills the session loads before the end of the first
  message that calls another tool; `compare` prints the counts per skill for
  two runs and exits non-zero when a skill's trigger count fell, when its
  near-miss count rose, or when a skill's prompt runs did not all complete
  in both files; each record names the commit or the hash of the listing
  it measured, the model, and the hash of its prompt
  (§covering-skill-loaded-before-acting).
- `smith-ctx-claude/scripts/lib/skills-invoked.mjs` and its test: the
  transcript scan that was inside `skill-claim-lint.mjs`, extracted so the
  gate, the router and the claim lint share it. A skill counts as loaded
  in the session when the main thread called the Skill tool for it and
  the call did not fail, or the harness delivered its body after a slash
  command, anywhere in the
  transcript; the skills the entry file always loads count as well. One
  transcript file is one session: a `/clear` starts a new file.
- `smith-guidance/scripts/lib/gh-command.mjs`: the reading of a `gh`
  command's subcommand, moved out of `external-write-guard.mjs` so the
  gate shares it.
- `smith-ctx-claude/scripts/skill-load-gate.mjs`, its table
  `smith-ctx-claude/skill-gate.json`, and its test: before a governed action
  runs, refuses it when the governing skill has not been loaded in the
  session (§covering-skill-loaded-before-acting). Governed actions: commit,
  push, pull-request create, edit, review and comment, a message draft to another
  person, a ticket write, a subagent spawn, a web fetch or search, a write
  to a `SKILL.md`, leaving plan mode. Command parsing reuses
  `smith-git/scripts/lib/git-command-tokenizer.mjs`. A tool call inside a
  subagent is let through: the transcript the hook is given is the main
  session's, and the spawn itself is governed.
- `smith-ctx-claude/scripts/turn-end-gate.mjs` and its test: a command
  hook that runs when a turn is about to end and refuses a last message
  that asks the owner whether the agent should check or verify something
  (§no-open-item-at-turn-end).
- `smith-ctx-claude/turn-end-judge.prompt.md`: the text of a prompt hook
  (`type: "prompt"`, a single call to a small model that the harness makes
  itself) registered on the same event. A command hook cannot call a model,
  so the judged layer is this separate registration. It sees the last
  message and nothing else of the turn, runs at every turn end, and passes
  at once a message that declares no gap and hands nothing to the owner.
  Otherwise it judges three statements: nothing is called unverified that
  the tools at hand could settle; no question is asked that the agent could
  answer itself; every item handed to the owner states what it is, where it
  lives, how many things it covers, what was done and the one thing needed
  (§no-open-item-at-turn-end, §owner-item-carries-its-context). Its
  `impossible` answer lets a turn end when the remaining step needs the
  owner.
- `smith-ctx-claude/scripts/stale-reference-check.mjs` and its test: before
  a commit, lists tracked files that still name a path the staged change
  deletes or renames, or a backticked name the staged change removes
  everywhere it touched; the commit proceeds when each is fixed or named
  under a `Left as is:` paragraph of the commit message
  (§change-reaches-every-reference).
- `smith-ctx-claude/scripts/hook-health-check.mjs` and its test: at session
  start, reports every registered hook whose file is missing or not
  executable, and prints the difference in hook registrations between the
  personal profile and the two other profiles. It never writes to a
  profile.
- `smith-ctx-claude/scripts/correction-census.mjs` and its test: counts the
  three corrections over the personal profile's sessions and prints counts
  and session totals only (§outcome-is-counted-the-way-the-baseline-was).
- `smith-ctx-claude/references/design.md`: the Architecture Decision Record
  (ADR) log that `smith-sdlc` defines, one file for the Claude Code steering
  subsystem (skills, hooks, profile settings), titled after the subsystem
  and not after this change. It is the record §change-carries-its-evidence
  asks for. Each entry fills every field of the template in
  `smith-sdlc/references/PLAYBOOK.md`; the sources and measurements go in
  "Decision drivers" and "Considered options", each with its URL and quoted
  passage or the command that reproduces it. Entries:
  - where a rule lives (hook, judged check, skill, or point-in-time record);
  - a judged check may refuse a turn only after it passes a replay of
    recorded turns, and is otherwise not registered;
  - skill loading is enforced at the governed action, with descriptions and
    the router as aids;
  - skill files hold no point-in-time content, and a citation carries its
    retrieval date everywhere except in a skill file;
  - the outcome is the owner's corrections recounted the way the baseline
    was, with a threshold of zero.
  A before-and-after count for one change goes in that change's commit
  message, which cites the entry it rests on.

Modified, in this repository:

- All 48 `smith-*/SKILL.md`: the description states what the skill is and
  when to use it; the `**Load if:**` line moves into the description; every
  line the lint reports is removed (45 lines in 16 files by the narrower
  search for dates and references that `design.md` gives; the lint's own
  rules find more). Where a rule still rests on an upstream issue
  or pull request, that locator moves to a document under the skill's
  `references/` folder and the skill file points to it; what the other
  lines recorded is kept in the commit message of the removal.
- `smith-guidance/SKILL.md`: the two rules that pull against each other
  ("report what was not verified" and "close gaps, don't just disclose
  them") become one statement: close what the tools at hand can close, and
  hand over only what the owner alone can give. The citation rule asks for
  a retrieval date on every citation except in a skill file, which carries
  the URL or path only.
- `smith-research/SKILL.md`: the same citation change.
- `smith-standards/SKILL.md`, `smith-validation/SKILL.md`,
  `smith-ctx-claude/skill-triggers.json`: the rules that ask for a locator
  on every claim say that in a skill file the locator is a URL or a path.
- `smith-ctx-claude/scripts/skill-router.mjs` and `skill-triggers.json`:
  the router acts only on prompts the owner typed, does not suggest a skill
  already loaded, loses its single-common-word patterns, and tells the
  agent to load with the Skill tool only. It gains a test. The hook is
  given the prompt text and nothing about who sent it, so "typed by the
  owner" is every prompt that does not open as a task notification or as
  a message from another session; a scheduled wakeup has no marker and
  still passes.
- `smith-ctx-claude/scripts/skill-claim-lint.mjs`: uses the shared scan and
  refuses a last message that claims a skill of this repository not
  loaded in the session, unless the turn is already continuing after a
  refusal; when no unloaded claimed name is a skill of this repository,
  the unloaded names get an advisory.
- `smith-skills/SKILL.md` (`AGENTS.md` already says it): one loading
  instruction, the Skill tool; in both files, the
  placement principle above; the standing rule that a correction made a
  second time becomes a hook, a judged statement or an evaluation.
- `tools/test/run.sh`,
  `smith-ctx-claude/references/HOOKS.md`: list and document the new hooks.

Outside this repository:

- The personal profile's `settings.json`: registers the new hooks, with a
  dated backup beside the file. The harness refuses an agent's edit of
  this file as self-modification unless the owner authorises it. Its `env`
  block sets `SLASH_COMMAND_TOOL_CHAR_BUDGET` to `20000` (ADR-003 of
  `design.md`; measurement under Risks below). A
  new rule file states that primary sources are read as raw text.
- The two other profiles: no change until the owner has accepted the exact
  difference for each.
- The 18 untracked project-local skills in another repository: the same
  description and point-in-time cleanup, edited in place.

#### Order of work

Each step is its own branch and pull request, small enough to review, and
each passes the repository's review, pre-ship and ship procedures. The
owner authorised, for every step, the push, the pull-request title and
body, and the merge into the default branch without a further yes, on two
conditions: the change ships through `/smith-ship`, and its tasks are
tracked in the task list and the plan file. Where a condition is not met,
each of those waits for the owner's yes.

1. `correction-census.mjs` with its test, and `design.md` with its five
   entries. The census comes first because every count this plan
   rests on is its output; `design.md` records reasons and no figures, and
   names the command or the source that gives each one. Later
   steps cite the entries of `design.md`.
2. `skill-lint.mjs` with tests, the removal of the lines it reports, and the
   citation and locator rule changes. The lint runs in the test runner from
   this step on, and on every write to a `SKILL.md` once step 7 registers
   it.
3. Descriptions for the 48 skills, restored from the commit before the
   compression and brought up to date. Before and after, each skill is run
   against about twenty should-trigger and should-not-trigger prompts; a new
   description is kept only where `compare` passes for its skill: the
   trigger count did not fall and the near-miss count did not rise. The lint
   gains its rule that a description says when to use the skill here, when
   the files satisfy it. The rules that told authors to write a `**Load
   if:**` line (`smith-skills/SKILL.md`, `smith-prompts/SKILL.md`,
   `README.md`) change in the same step. After this step merged, a session
   on the default model and one on a model with a 200,000-token window
   each quoted the description they saw for every smith skill, and the
   dropped ones were counted; the result is under Risks.
4. `skills-invoked.mjs`, `skill-load-gate.mjs`, the router changes and the
   `skill-claim-lint.mjs` change, with tests.
5. `turn-end-gate.mjs`, `turn-end-judge.prompt.md` and the
   `smith-guidance/SKILL.md` change, with tests and the replay described
   under Proof. The prompt hook is registered only if the replay meets its
   bar.
6. `stale-reference-check.mjs` and `hook-health-check.mjs`, with tests.
7. Registration in the personal profile. Then the exact difference for each
   of the two other profiles, shown to the owner one at a time.
8. The 18 project-local skills.
9. The recount of §outcome-is-counted-the-way-the-baseline-was, once 14
   days and 200 sessions have passed since step 7.

#### Risks

- A model that reviews another model's output can make things worse. In
  the ContextCov study the reviewing model left 50.3% of patches clean
  against 67.0% with no feedback. The judged layer is therefore held to a
  replay bar before it may refuse a turn, and below the bar it is not
  registered at all, not even as advice.
- A plain phrase match is too blunt to refuse on: over the baseline's 1,089
  last messages it fires on 126 and catches 16 of the 28 the owner answered
  by pointing at a loose end. The program-decided layer refuses only the narrow question
  pattern; the rest is judged.
- A gate that refuses a turn can loop. The harness stops after eight
  refusals in a row; the command hook reads the flag that says the turn is
  already continuing because of a refusal, and the prompt hook answers
  `impossible` when the only remaining step needs the owner.
- The prompt hook adds one small-model call to every turn end, with a
  30-second limit; a call that times out gives no decision and the turn
  ends. It judges the last message only, so it cannot tell whether a claim
  of "done" was backed by output earlier in the turn, nor whether every
  part of the request that does not depend on the owner was finished, the
  first clause of §owner-item-carries-its-context. Both stay with review
  and with the text of `smith-guidance/SKILL.md`; the recount of loose-end
  corrections shows whether that is enough.
- Text that is not the owner's is matched by the router as if it were a
  request: in the sessions of this repository, 270 of 617 router events
  followed a task notification (179) or a message from another session
  (91), and none followed text fed back by a hook. The router change
  (owner-typed prompts only) removes that path and ships before the gates
  are registered.
- A hook that exits with an ordinary error, times out, or is registered
  under a mistyped path fails open without notice. Every new hook has a
  test, and the health check reports dead registrations at session start.
- A suggestion to load a skill is mostly not followed: in the baseline the
  pull-request skill was loaded in 25 of the 88 sessions where the router
  suggested it, and 39 of 47 descriptions had a use-when clause when the
  router was found necessary. Descriptions and the router therefore cannot
  carry §covering-skill-loaded-before-acting; the gate does. For a
  task with no governed action the requirement rests on the description and
  the router, and the recount shows whether that is enough.
- Descriptions use the skill listing's budget, and descriptions that do
  not fit are dropped silently, those of the least-invoked skills first.
  The listing of the personal profile (138 skills, 40,651 characters) is
  over the default budget at any description length. Measured on
  2026-10-02 after step 3 merged, in unsaved headless sessions asked to
  quote the description they see for every smith skill, the answers
  compared with the skill files by script (the default budgets are the
  ones each session printed in its debug log):
  - Default model, default budget 30,000: all 48 smith descriptions kept.
  - Model with a 200,000-token window, default budget 8,000: none kept; a
    second prompt found 11 of the 138 skills with a description, all
    built in.
  - The same model with `SLASH_COMMAND_TOOL_CHAR_BUDGET` set: 18 of 48
    kept at 12,000 (the most used ones), 31 at 14,000, 44 at 16,000, 47 at
    18,000, all 48 at 20,000. At 20,000 the default model keeps all 48 as
    well. The value has the same effect from the `env` block of a settings
    file (`--settings «file»`, measured at 16,000 and 20,000).
  So the personal profile sets 20000. That is half the listing: the
  descriptions of unused plugin skills are still dropped, and the default
  model loads less than under its own default. Measure again when skills
  are added or descriptions grow.
- The trigger rates are measured on one model, in a session that lists
  only the 48 skills and the built-in ones. One run per prompt moved a
  description that had not changed by one prompt in ten; 13 skills are run
  three times on both sides and the other 35 once, because three runs of
  every prompt exhausted the subscription's usage window. A fall of any
  size counts as a fall: the description is revised and every prompt is
  measured again, since a changed description changes the listing every
  session sees. The measuring session raises the listing budget so that no
  description is dropped; it compares wording, not what the harness drops
  in a real session, and it does not save its sessions, so they never
  enter the recount.
- The lint can refuse legitimate text: a date format given as an example, a
  placeholder. Placeholders and format patterns are allowed, and the 48
  files must pass before the write-time check is registered.
- `stale-reference-check.mjs` covers paths and backticked names. A changed
  number, rule or behaviour is not decidable by it; those rest on the
  judged layer and on review.
- The census reads sessions of other projects under the personal profile.
  It prints counts and session totals only, and its test asserts that no
  message text appears in its output.
- The threshold of zero in the recount is strict; one correction reports
  the outcome as not reached. That is the specification, not a defect.

#### Proof

- §no-open-item-at-turn-end, §owner-item-carries-its-context: the replay
  runs the command hook and the prompt text, on the model the hook will
  use, over the baseline's 1,089 last messages that the owner answered.
  The census prints counts only, so the replay script of step 5 selects
  those messages with the census's own matching rules and is checked
  against its totals (1,089 answered, 28 answered by pointing at a loose
  end). Bar for the prompt hook to be
  registered: it flags at least 14 of the 28 messages the owner answered by
  pointing at a loose end, and at most 10% of the other 1,061. Tests of the command hook cover the
  refusal and the already-continuing flag; the replay set includes turns
  whose only remaining step needed the owner.
- §change-reaches-every-reference: tests with a renamed path and a removed
  name still referenced elsewhere, in both directions, and the `Left as
  is:` paragraph. The health-check test covers a profile difference.
- §covering-skill-loaded-before-acting: a test for every row of
  `skill-gate.json`, refused without the skill and allowed with it; the
  trigger-rate comparison of step 3; one live session in which a governed
  action is attempted without its skill.
- §skill-file-holds-no-point-in-time-content: one failing fixture per lint
  rule; the 48 skill files pass; step 2 removes or rewrites no existing
  line of a document under `references/`, it only adds to them.
- §change-carries-its-evidence: every commit of steps 2 to 6 cites the
  `design.md` entry it rests on; each entry has every template field filled
  and, for each driver, a URL with a quoted passage or a command with its
  output.
- §outcome-is-counted-the-way-the-baseline-was: `correction-census.mjs`
  produces the baseline (1,490 owner-typed messages, 1,068 of them
  distinct, in 303 sessions, 95 typed while a turn was running; 30
  messages in 20 sessions for the loose-end
  correction, 130 in 84 for naming an unloaded skill, 11 in 10 for
  point-in-time content in a skill) and, after the period, the recount
  with the same command and a `--since` argument.
- The whole hook suite, `tools/test/run.sh`, passes
  with the new tests listed in it.

## 2026-12-20: correction of a Proof command

Proof command 3 of the first plan above searched `smith-ctx-claude/SKILL.md` for `auto-context-reset/spec.md`, the document's path before it moved to `docs/smith-ctx-claude/scripts/enforce-clear.sh/spec.md`; it now searches for `enforce-clear.sh/spec.md` and prints `1`.
