# Plan: smith-guidance locator pointer (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-guidance/SKILL.md`: the notice line and the first bullet of
  "Communication Standards".
- the test of the locator pointer: new; replaced by checks on 2026-12-16.
- `docs/smith-guidance/`: these documents. No ADR: the change takes no
  decision that outlives it.

## Order of work

1. `docs(smith-guidance): add intent, spec and plan for the locator pointer`.
2. `docs(smith-guidance): point the locator rule to the identifier skill`:
   the test, seen failing first, then the rule text, in one commit because
   the test checks the rule's text.

## Risks

- A later change of the `Locator` section changes its hash; the anchor
  check then fails until the pointer is updated (`smith-axiom-identifier/SKILL.md`,
  "Before You Finish").
- The test pins the bullet's wording, so a rewording changes the test in
  the same commit.

## Proof

- the test of the locator pointer failed before the change, naming each unmet
  requirement, and printed `PASS: locator-pointer` after it; its checks are
  the Proof of 2026-12-16.
- `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.
- `sh tools/test/run.sh smith-guidance/scripts/tests`
  prints a pass for the test.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-07: anti-sycophancy unit

### Files that change

- `smith-guidance/SKILL.md`: the section "Anti-Sycophancy".
- `docs/smith-guidance/`: these documents. No ADR: the unit is a decision
  the owner already took.

### Order of work

1. `docs(smith-guidance): add intent, spec and plan for one sycophancy unit`.
2. `docs(smith-guidance): replace anti-sycophancy lines with one unit`.

### Risks

- A skill that names a deleted line would dangle; Proof command 3 searches
  for them.
- No test pins the wording; the Proof commands are run by hand.

### Proof

Run in the repository root.

1. `git grep -n -A6 '^## Anti-Sycophancy' -- smith-guidance/SKILL.md`
   prints the heading and the three rules;
   `git grep -n -E 'Raise concerns unprompted|Great idea|restate its strongest|Keep a well-evidenced|Check your own findings|To disagree|Challenge assumptions' -- smith-guidance/SKILL.md`
   prints nothing.
2. `git grep -n -c '^## Anti-Sycophancy' -- smith-guidance/SKILL.md`
   prints `smith-guidance/SKILL.md:1`.
3. `git grep -n -E 'Raise concerns unprompted|Great idea' -- . ':!docs'`
   prints nothing.
4. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0 and
   `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
   prints `anchor-signatures PASS`.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-07: decided wording of seven rules

### Files that change

- `smith-guidance/SKILL.md`: seven rules reworded.
- `docs/smith-guidance/`: these documents. No ADR: the wording is decided.

### Order of work

1. `docs(smith-guidance): add intent, spec and plan for seven rule rewrites`.
2. `docs(smith-guidance): reword seven rules as decided`.

### Risks

- The change-ownership rule leaves out the decided list of search kinds, to
  keep an always-loaded rule free of an example list; the owner may want it
  back.
- No test pins the wording; the Proof commands are run by hand.

### Proof

Run in the repository root. Each command shows the old text at the base
of the stack and the expected output on the branch.

1. `git grep -n -F 'rests on the' -- smith-guidance/SKILL.md` prints one
   line; `git grep -n 'never assume their' -- smith-guidance/SKILL.md`
   prints nothing.
2. `git grep -n -F 'Follow the existing style of what is edited instead of restyling it' -- smith-guidance/SKILL.md`
   prints one line; `git grep -n 'still point out problems' -- smith-guidance/SKILL.md`
   prints nothing.
3. `git grep -n -F 'A recommendation that depends on current practice cites the latest' -- smith-guidance/SKILL.md`
   prints one line; `git grep -n 'When you can browse' -- smith-guidance/SKILL.md`
   prints nothing.
4. `git grep -n -F 'A report gives its result with the method and coverage behind it' -- smith-guidance/SKILL.md`
   prints one line; `git grep -n -E 'Before explaining a surprising result|confirm the check ran' -- smith-guidance/SKILL.md`
   prints two lines.
5. `git grep -n -F 'Access to a resource does not make it changeable' -- smith-guidance/SKILL.md`
   prints one line; `git grep -n 'Reaching it never makes it yours' -- smith-guidance/SKILL.md`
   prints nothing.
6. `git grep -n -F 'Show the drafted rule in the same reply' -- smith-guidance/SKILL.md`
   prints one line; `git grep -n 'Draft it and show it' -- smith-guidance/SKILL.md`
   prints nothing.
7. `git grep -n -F 'contradict a stated pass condition' -- smith-guidance/SKILL.md`
   prints one line; `git grep -n 'unexpected results' -- smith-guidance/SKILL.md`
   prints nothing.
8. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0 and
   `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
   prints `anchor-signatures PASS`.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-13: example in a decision request, scope of a reply

### Files that change

- `smith-guidance/SKILL.md`: one bullet and one line in "A decision
  carries its full conditions".
- `docs/smith-guidance/`: these documents and the ADR
  `adr/2026-12-13-reply-scope.md`, with an `adr/README.md` that points to
  `docs/smith-axiom-identifier/adr/README.md`.

### Order of work

1. `docs(smith-guidance): add intent, spec and plan for reply scope`.
2. `docs(smith-guidance): record the reply-scope decision`.
3. `docs(smith-guidance): add a decision example and the reply scope`.

### Risks

- `smith-guidance` is always loaded and stays over its 2,000-token
  budget; the change adds 26 tokens and cuts nothing.
- No test pins the wording; the Proof commands are run by hand.

### Proof

Run in the repository root; each command asserts by its exit status.

1. `git grep -n -A2 -e '- A concrete example or quote of the subject' -- smith-guidance/SKILL.md | grep -q "A reply answers only the question it was given, at that question's scope."`
   exits 0: the reply line follows the bullet.
2. `git grep -n -A2 -e "A reply answers only the question it was given, at that question's scope." -- smith-guidance/SKILL.md | grep -q -F '**Ask or decide:**'`
   exits 0: "**Ask or decide:**" follows the reply line.
3. `test "$(uv run --with tiktoken python -c "import tiktoken;print(len(tiktoken.get_encoding('cl100k_base').encode(open('smith-guidance/SKILL.md').read())))")" = 2273`
   exits 0 (2247 before the change).
4. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0 and
   `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
   prints `anchor-signatures PASS`.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-13: decided rule texts

### Files that change

- `smith-guidance/SKILL.md`: the rules named in `spec.md` of this date.
- `docs/smith-guidance/`: these documents. No ADR: the wording is decided.

### Order of work

1. `docs(smith-guidance): add intent, spec and plan for decided rule texts`.
2. `docs(skills): apply decided rule texts to always-loaded skills`, with the
   `smith-removal` and `smith-principles` changes of the same date.

### Risks

- `smith-guidance` stays over its 2,000-token budget; the change makes it
  shorter (2,273 to 2,162 tokens, cl100k_base) and cuts no other text.
- The "Related" entry for `smith-validation` stays; see the open question
  of `intent.md`.
- No test pins the wording; the Proof commands are run by hand.

### Proof

Run in the repository root.

1. `git grep -c -F 'A statement about a rule quotes' -- smith-guidance/SKILL.md`
   prints `1`; `git grep -c -F 'unverified — checking now' -- smith-guidance/SKILL.md`
   prints nothing.
2. `git grep -c -F 'When no source was checked, it says so' -- smith-guidance/SKILL.md`
   prints `1`; `git grep -c -F 'Otherwise it states' -- smith-guidance/SKILL.md`
   prints nothing.
3. `git grep -c -F 'A report gives its result with the method and coverage' -- smith-guidance/SKILL.md`
   prints `1`; `git grep -c -F 'load `@smith-validation/SKILL.md` first' -- smith-guidance/SKILL.md`
   prints nothing.
4. `git grep -c -E 'ExitPlanMode|on Claude Code|tool.s equivalent' -- smith-guidance/SKILL.md`
   prints nothing.
5. `git grep -c -F 'A reply puts at most one' -- smith-guidance/SKILL.md` and
   `git grep -c -F 'within the last five replies' -- smith-guidance/SKILL.md`
   print `1` each; `git grep -c -E 'last ~5 turns|Ask one per turn' -- smith-guidance/SKILL.md`
   prints nothing.
6. `git grep -c -F 'words that were not shown' -- smith-guidance/SKILL.md` and
   `git grep -c -F 'if it applies to another task or repository' -- smith-guidance/SKILL.md`
   print `1` each; `git grep -c -E 'unseen|what you do in another task' -- smith-guidance/SKILL.md`
   prints nothing.
7. test "$(uv run --with tiktoken python -c "import tiktoken;print(len(tiktoken.get_encoding('cl100k_base').encode(open('smith-guidance/SKILL.md').read())))")" = 2162 exits 0 (2273 before the change).
8. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0 and
   `GITHUB_REPOSITORY=tianjianjiang/smith sh smith-preflight/scripts/anchor-signatures.sh`
   prints `anchor-signatures PASS`.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-13: the done-and-flag bullet leaves

### Files that change

- `smith-guidance/SKILL.md`: one bullet removed.
- `docs/smith-guidance/`: these documents. No ADR: the decision is
  `docs/smith-axiom-objective/adr/2026-12-13-done-and-flag-rule.md`, and
  the other files of the change are listed in
  `docs/smith-axiom-objective/plan.md` of the same date.

### Order of work

The commits are those of `docs/smith-axiom-objective/plan.md` of the same
date.

### Risks

- `smith-guidance` stays over its 2,000-token budget (recorded deviation);
  the change makes it shorter and cuts no other text.
- No test pins the wording; the Proof commands are run by hand.

### Proof

Run in the repository root.

1. `git grep -n -e "Report done only after verification" -e "flag empty results" -- smith-guidance/SKILL.md`
   prints nothing; `git grep -c -F "Close a gap (sampled subset" -- smith-guidance/SKILL.md`
   and `git grep -c -F "Prefer a scripted full scan" -- smith-guidance/SKILL.md`
   print `1` each.
2. `uv run --with tiktoken` counts `smith-guidance/SKILL.md` in
   `cl100k_base` tokens below the 2162 of `origin/main`.
3. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-16: the locator-pointer test is erased

The test `locator-pointer` carried out three scenarios of `spec.md`. The
notice line and the anchor hashes (§pointer-notice and §anchors-hold) are
checked for every skill by `smith-axiom-identifier/scripts/verify-anchors.sh`,
whose own test is `tests/smith-axiom-identifier/scripts/verify-anchors.sh`, so
no check is lost there. What only this test checked is that the bullet holds
the pointer (§locator-pointer); that is Proof command 1 below. Its second
half, that the bullet does not restate two phrases of the former locator
rule, guarded the one rewrite that made the bullet a pointer and states no
invariant, so it goes.

### Files that change

- the test `locator-pointer`, in `smith-guidance/scripts/tests/`: erased by `git rm` in the
  reviewable diff.
- This folder.

### Risks

- A reworded bullet makes command 1 print `0` until the command follows it.

### Proof

Run in the repository root.

1. `awk '/^- Give every source and finding a locator/ { on = 1; print; next } on && /^- / { exit } on { print }' smith-guidance/SKILL.md | grep -c -F '#locator-v'`
   prints `1`.
2. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0 and prints
   `0 problems`; it reports a missing or misplaced pointer notice line.

### Definition of done

What the repository requires of every change: the quality gates of
`smith-dev`, a `smith-preflight` GO, and a converged `smith-review` with its
receipt.
