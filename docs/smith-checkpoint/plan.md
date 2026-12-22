# Plan: correct the Basic-Memory citations (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `docs/smith-checkpoint/scripts/write-checkpoint.sh/spec.md`: the
  rationale of §S2.
- `docs/smith-checkpoint/scripts/write-checkpoint.sh/plan.md`: the
  `read-note` entry and the risk about `--project`.
- the test of the citations: new, run by `tools/test/run.sh`; replaced by
  Proof commands on 2026-12-16 (see below).
- `docs/smith-checkpoint/`: these documents.

## Order of work

1. `docs(smith-checkpoint): add intent, spec, ADR and plan`.
2. `docs(smith-checkpoint): cite the unknown-project error correctly`: the
   two citations and the test, in one commit because the test checks them.

## Risks

- The test pins the cited names, so renaming the function in
  `smith-checkpoint/scripts/write-checkpoint.sh` changes the test.
- The four kept line numbers go stale when the documented Basic-Memory
  release changes.

## Proof

- the test of the citations printed `PASS: basic-memory-citations`, and
  against `origin/main`'s two documents it printed `FAIL:` lines naming
  `project_service.py:526` and `read-note`; its checks are the Proof of
  2026-12-16.
- `sh tools/test/run.sh --all` prints `ALL PASS`.
- `basic-memory tool read-note x --project nosuch --local` on 0.22.1 prints
  `Project not found: 'nosuch'`.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-22: scripts and evidence live in a durable path

### Files that change

- `smith-checkpoint/SKILL.md`: one new section, "Files a later work thread
  relies on", between "What to capture" and "Compression Requirements".
- `smith-validation/SKILL.md`: "Checkpoint hygiene" points to that section.
- `smith-bm/SKILL.md`: one bullet under Tools, the `.txt` suffix fact.
- `evals/smith-checkpoint/SKILL.md/`: cases `body-sections-kept`
  (protects), `durable-path-recorded` and `suffix-fact-in-smith-bm` (goals),
  and their entries in `eval.yaml`; `evals/smith-validation/SKILL.md/`: case
  `hygiene-points-to-checkpoint` and its entry. Written, not run; see
  `smith-skills` "Quality Assurance for a Skill Change".
- `docs/smith-checkpoint/`: these documents and
  `adr/2026-12-22-durable-evidence-in-checkpoint.md`,
  `adr/2026-12-22-rule-text-scope.md`.

### Order of work

1. `docs(smith-checkpoint): add docs for durable scripts and evidence`.
2. `feat(smith-checkpoint): keep a task's scripts and evidence durable`: the
   eval cases, then the three skill edits.

### Risks

- The Next guidance of `smith-checkpoint/SKILL.md` is edited by another
  change; the new section sits above "Compression Requirements", so the two
  hunks do not meet. Rebase if that change lands first.
- The Basic-Memory locators go stale when the documented release changes;
  they name a commit, as the others of `smith-bm/SKILL.md`.

### Proof

Let `RANGE` be `sed -n '/^## Files a later work thread relies on/,/^## Compression/p' smith-checkpoint/SKILL.md`.

1. `$RANGE | grep -o -e 'durable path' -e 'in the turn it is written or cited' | wc -l` prints `2` (§durable-path).
2. `$RANGE | grep -o -e 'Related' -e 'SHA-256' | wc -l` prints `2` (§path-recorded).
3. `$RANGE | grep -c 'Only a file that no memory needs may stay in a temp folder'` prints `1` (§temp-only-unneeded).
4. `grep -n -e 'Files a later work thread relies on' -e 'census' -e 'persisted to' -e 'Known gap' smith-validation/SKILL.md` prints the four terms, and `grep -c 'move it somewhere' smith-validation/SKILL.md` prints `0` (§hygiene-points-here).
5. `grep -n '\.md\.txt' smith-bm/SKILL.md` prints one line holding `.html.txt`, `hash it after the write`, `runtime/storage.py` and `indexing/batch_indexer.py`; `grep -o 'basic-memory/blob/[0-9a-f]*' smith-bm/SKILL.md | sort -u` prints one line (§suffix-in-smith-bm).
6. `grep -l 'Files a later work thread relies on' */SKILL.md` prints `smith-checkpoint/SKILL.md` and `smith-validation/SKILL.md`, and `$RANGE | grep -c '\.txt'` prints `0` (§stated-once).
7. `sh smith-axiom-identifier/scripts/verify-anchors.sh` prints no problem.
8. `sh tools/test/run.sh --all` prints `ALL PASS`.

### Definition of done

The entries are those of the section "Definition of done" above.

## 2026-12-18: locators of 1.1.0, backend facts in smith-bm

The files that change, the order and the proof are in
[`docs/smith-bm/plan.md`](../smith-bm/plan.md). The documents of this
folder change only in their locators into Basic-Memory (now 1.1.0, commit
pinned, checked 2026-12-18) and in the decision record
`adr/2026-12-06-cite-wrong-locators.md`, now `accepted`.

## 2026-12-09: loop pointers

The audit rounds of `smith-checkpoint/SKILL.md` item 5 point to the
objective anchors. The plan is in
[`docs/smith-tests/plan.md`](../smith-tests/plan.md) under the same date.

## 2026-12-16: the citation test becomes Proof commands

The test `basic-memory-citations` only searched two documents and one script
for names. A search of a document is not kept as a test, so its checks are
the commands below. The check that `write-checkpoint.sh` still defines the
function that the plan names stays here too: the behaviour of that
function is tested by `tests/smith-checkpoint/scripts/write-checkpoint.sh`,
and no other test names the function.

### Files that change

- the test `basic-memory-citations`, in `smith-checkpoint/scripts/tests/`: erased by `git rm` in the
  reviewable diff; no other test carries these checks.
- `docs/smith-checkpoint/`: these two sections.

### Risks

- A rename of `write_and_verify_basic_memory` in the script leaves the plan
  naming the old function until someone runs command 3.

### Proof

Run in the repository root. `DIR` is
`docs/smith-checkpoint/scripts/write-checkpoint.sh`.

1. `git grep -L 'resolve_project_identifier' -- $DIR/spec.md $DIR/plan.md`
   prints nothing.
2. `git grep -n -e 'project_service.py:526' -e 'not found in configuration' -e 'write_to_basic_memory' -- $DIR/spec.md $DIR/plan.md`
   prints nothing.
3. `git grep -n 'read-note' -- $DIR/plan.md smith-checkpoint/scripts/write-checkpoint.sh`
   prints nothing, and
   `git grep -c 'write_and_verify_basic_memory()' -- smith-checkpoint/scripts/write-checkpoint.sh`
   prints `smith-checkpoint/scripts/write-checkpoint.sh:1`.

### Definition of done

What the repository requires of every change: the quality gates of
`smith-dev`, a `smith-preflight` GO, and a converged `smith-review` with its
receipt.

## 2026-09-08: moved from `smith-checkpoint/references/plan.md`

### Fix smith-checkpoint's over-strict token budget

#### Context

Mike observed that `smith-checkpoint` "almost always over summarize/trim/truncate,"
undermining its own stated purpose: "faithful and complete handover between
sessions" (`smith-checkpoint/SKILL.md:8` — "Capture what would otherwise be
lost across sessions").

Investigation (two read-only Explore agents) confirmed the root cause is
instructional, not code:

- `smith-checkpoint/SKILL.md:27` states a hard-sounding **"Target: <400
  tokens per checkpoint body"** with no stated exception for complex
  sessions.
- `smith-checkpoint/SKILL.md:112-113` repeats the same `<400 tokens` framing
  in the drafting step of the Procedure.
- The only code-level enforcement is `write-checkpoint.sh:95-102`
  (`warn_if_body_exceeds_budget`), which prints a **stderr warning** past
  1600 bytes and does **not** truncate or summarize anything — `body=$(cat
  "$body_path")` (`write-checkpoint.sh:113`) passes the drafted body through
  verbatim.
- Meanwhile `SKILL.md:153` brands an incomplete checkpoint ("not successful
  until all three backend writes succeed") as the actual failure mode.

Nothing in the skill reconciles these two requirements. Because the
instructions are the only enforcement mechanism (the script never trims),
the drafting agent reads "<400 tokens" as a hard ceiling and cuts durable
content to fit it — the over-summarization/trimming Mike is seeing. The fix
is to rewrite the instructional language so completeness is explicitly the
binding requirement and the token figure is a non-binding starting aim, and
to reword the script's warning message to match (still a warning, never a
truncation).

Per Mike's directions: apply the `smith-sdlc` artifact chain to this fix
(`intent.md` → `spec.md` → this `plan.md`), and per his correction, place
these SDLC artifacts in the skill's own `references/` folder — the
convention this agentskills.io-compliant repo already uses for skills'
durable supplementary docs (e.g. `smith-sdlc/references/PLAYBOOK.md`,
`smith-mode-plan-claude/references/HOOKS.md`).

#### Files that change

- `smith-checkpoint/references/intent.md` — new. Problem/outcome/affected
  systems/constraints per the `smith-sdlc` intent template
  (`smith-sdlc/references/PLAYBOOK.md:30-48`).
- `smith-checkpoint/references/spec.md` — new. EARS + Given-When-Then
  requirements contract per smith's addition to the playbook
  (`smith-sdlc/references/PLAYBOOK.md:61-82`), covering: budget language is
  a guideline not a ceiling; completeness takes precedence in any conflict;
  the warning stays non-blocking.
- `smith-checkpoint/references/plan.md` — new. This plan, committed as the
  Build-stage artifact per `smith-sdlc/SKILL.md:156-163`.
- `smith-checkpoint/SKILL.md` — edit:
  - `## Compression Requirements` (lines 25-27): replace the hard `Target:
    <400 tokens` line with a guideline framing — e.g. "**Guideline**: aim
    for ~400 tokens per checkpoint body when the content allows it.
    Completeness is the binding requirement: never drop a decision,
    file:line anchor, PR/commit reference, or open follow-up to fit this
    number. An oversized-but-complete checkpoint is a successful
    checkpoint; a compact-but-incomplete one is not (see `SKILL.md:153`)."
  - Procedure step 4 (lines 112-113): update `<400 tokens` framing to match
    — "Draft the body (~400 tokens as a starting aim — extend as needed to
    capture everything durable; do not omit content to hit the number)."
- `smith-checkpoint/scripts/write-checkpoint.sh` — edit
  `warn_if_body_exceeds_budget` (lines 95-102): reword the stderr message
  so it reads as an informational conciseness check rather than an implied
  hard limit, e.g. "Note: body is ${bytes} bytes (guideline ~1600); keep it
  if the content is necessary for a complete handover." No behavior change
  — it already only warns and never truncates.

No changes needed to `extract-session-facts.sh` (its `MAX_FILES=30` cap is
an unrelated, already-reasonable line-count guard, not a token-budget
mechanism) or to `scripts/tests/write-checkpoint.test.sh` (confirmed via
grep: no test asserts on the exact warning wording).

#### Order of work

1. Write `smith-checkpoint/references/intent.md`.
2. Write `smith-checkpoint/references/spec.md`.
3. Copy this plan to `smith-checkpoint/references/plan.md` (Build-stage
   artifact, committed alongside the diff per `smith-sdlc`).
4. Edit `smith-checkpoint/SKILL.md` per above.
5. Edit `smith-checkpoint/scripts/write-checkpoint.sh` per above.
6. Run the existing test suite:
   `tests/smith-checkpoint/scripts/write-checkpoint.sh`.
7. Create branch/worktree (branch-guard requires this before any edit —
   already pending since plan mode blocked edits until now), commit with a
   message describing the fix, and report back. Push only if explicitly
   authorized (per `@smith-guidance` external-writes rule) — commit is
   already covered by "actually fix it," push is not, so ask before
   pushing.

#### Risks

- Loosening the budget language could regress toward the *other* failure
  mode (bloated, unfocused checkpoints) if "completeness wins" is read as
  license to include transient chatter. Mitigated by keeping the existing
  "Durable only" scoping (`SKILL.md:18-23`) and "Use references, not
  content duplication" format rules (`SKILL.md:29-33`) unchanged — only the
  budget-vs-completeness precedence changes, not what counts as durable.
- `spec.md`'s EARS+GWT requirements must stay verifiable by re-reading the
  edited `SKILL.md`/`write-checkpoint.sh` text, not just by narrative
  description, so the contract is checkable later.

#### Proof

- `write-checkpoint.sh`'s test suite passes unchanged (`scripts/tests/write-checkpoint.test.sh`).
- Manual re-read of the edited `SKILL.md` and `write-checkpoint.sh` sections
  confirms: (a) no hard token ceiling remains in the prose, (b) the
  precedence of completeness over the token guideline is explicit, (c) the
  script still only warns (grep for `exit` near `warn_if_body_exceeds_budget`
  shows no exit-on-budget path, before and after).
