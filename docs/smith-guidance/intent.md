# Intent: smith-guidance points to the locator anchor

## Problem

`smith-guidance/SKILL.md`, "Communication Standards", states its own rule
for the locator of a source or finding: "a URL or `path:line`; outside
skill files a commit or ticket also works, and a URL gets its retrieval
date". The `Locator` anchor of `smith-axiom-identifier`
(`smith-axiom-identifier/SKILL.md`) states the rule in full, with line
locations in the RFC 5147 form, and says that its rule wins until
`smith-guidance` migrates. Two statements of one rule differ today: the
guidance names `path:line`, the identifier skill names `#line=«start»,«end»`.

## Proposed outcome

- The first bullet of "Communication Standards" keeps the duty to give
  every source and finding a locator a reader can open, and gets the
  locator form from a pointer to the `Locator` anchor.
- The file carries the pointer notice line once, above its first pointer.
- `smith-axiom-identifier/scripts/verify-anchors.sh` passes on the
  repository, so the pointer's hash matches the section it names.

## Affected users and systems

- Every agent session that loads `smith-guidance`, which is always loaded.
- Authors of skill files, who read the locator rule there.
- `smith-axiom-identifier/scripts/verify-anchors.sh`, which checks one
  more pointer.

## Constraints

- Pointer form, notice line and target follow `smith-axiom-identifier`;
  `smith-guidance` restates none of them.
- The anchor's version is the one in the identifier skill at the time of
  the change.
- This is the second pull request of the stack; the first migrates
  `smith-standards` (`docs/smith-standards/`).

## Open questions

- None.

## Out of scope

- The split of `smith-guidance` into smaller skills, named in
  `docs/smith-axiom-identifier/intent.md` as part of the contract step.
- The "Transition" statement in `smith-axiom-identifier/SKILL.md`, which
  ends after both skills migrate; it belongs to that skill's subject.
- Heading-text and positional references in other skills.

## 2026-12-07: one anti-sycophancy unit

### Problem

The "Anti-Sycophancy" section of `smith-guidance/SKILL.md` holds seven
lines, written as postures of the assistant: "Raise concerns unprompted",
"Judge an idea before praising it; never open with ...", "Before answering
an opposing view, restate its strongest form", "Check your own findings as
hard as the user's plan", and a five-step disagreement ritual. Two of them
ascribe a disposition to the assistant, one is a style rule about opening
words, and the set mixes cases in single sentences. The purpose of the
section is to keep a joint decision of the user and the agent from turning
into a rubber stamp in either direction.

### Proposed outcome

The section holds one unit of three rules, each stating one check on the
text of a reply:

- A recommendation matches the evidence cited.
- A user premise that the evidence contradicts is named, with that
  evidence.
- The user's final decision is carried out.

### Affected users and systems

- Every agent session, because `smith-guidance` is always loaded.
- `smith-dialectic`, `smith-clarity`, `smith-analysis` and `smith-dev`,
  which point to "anti-sycophancy" by name; the heading stays.

### Constraints

- The three rules are worded as decided: no positive and negative case in
  one sentence, and none of the words "new", "user supplies" or "whoever".
- Only the section "Anti-Sycophancy" changes.

### Open questions

- Whether the failure cases that belong to each rule are written down. No
  record names the place where they go, and a list of cases in an
  always-loaded rule is excluded; they are not built.
- Whether the owner confirms the erasure of the seven old lines. The
  unit's own wording is decided; the line-by-line erasure follows from it.

### Out of scope

- The reply form and the other rewrites of `smith-guidance`: their own
  changes of the same stack.

## 2026-12-07: decided wording of seven rules

### Problem

Seven rules of `smith-guidance/SKILL.md` still read as before the wording
was decided:

- "Read the relevant files before proposing a change; never assume their
  contents" names no check that a reader can make.
- "Follow the existing style of what you edit ...; still point out problems
  you notice" addresses the editor and adds a posture.
- "When you can browse ... research current best practices ..." depends on
  the assistant's ability to browse, and states a default, not a
  citation.
- The rule on a result that differs from a recorded decision and the rule
  on something absent, clean or done give no rule on what a report holds.
- "Before proposing a change to something others use or own, find out who
  ..." is addressed to the assistant and names no evidence.
- "Draft it and show it the same turn" says "turn", where the rule is
  about a reply.
- "flag empty or unexpected results" leaves "unexpected" undefined.

### Proposed outcome

Each rule reads as decided:

- A proposed change, and every claim it makes about a file, rests on the
  text of the sections it cites, as read, not as recalled or skimmed.
- Existing style is followed; the posture clause is gone.
- A recommendation that depends on current practice cites the latest
  evidence found and the strongest, a primary source ranking above a
  secondary one, both cited when they are two sources; otherwise it states
  that no source was checked.
- A report gives its result with the method and coverage behind it, and
  with any deviation from the recorded protocol. The two earlier clauses on
  recorded decisions and on the check that ran stay.
- A proposed change to something others use or own names what depends on it
  and the owner and purpose of a shared or production resource, each with
  the evidence URL of the search that found it; when the search finds
  neither, the reply asks the user; access does not make a resource
  changeable.
- The drafted rule is shown in the same reply.
- Empty results and results that contradict a stated pass condition, a
  control check, or an earlier measurement of the same quantity are
  flagged.

### Affected users and systems

- Every agent session, because `smith-guidance` is always loaded.

### Constraints

- The wording is the decided wording; no parenthetical list of examples is
  added to an always-loaded rule, so the decided list of search kinds in the
  change-ownership rule is left out.
- No anthropomorphism.

### Open questions

- Whether the two earlier clauses of the rule on recorded decisions and on
  the check that ran stay once the new report rule exists. They stay
  here, since no record approves their removal.
- Whether the owner confirms the wording of the change-ownership rule, which
  was to be finalized at the time of the change, and the adopted rewrites.
- Whether the three failure cases of the first rule are written down. No
  record names the place where they go; they are not built.

### Out of scope

- A rule that a boundary stated by the user is lifted only by the user, and
  the reply form: no recorded wording yet.
- The defined term "the change": no ruling backs it.

## 2026-12-13: example in a decision request, scope of a reply

### Problem

The paragraph "A decision carries its full conditions" in "Operating
Discipline" of `smith-guidance/SKILL.md` lists five parts of a request. A
request that holds all five can still leave the reader unable to tie the
subject to a case they know, because no part asks for a concrete example
or quote. The paragraph also says nothing about the reply: a short answer
such as "yes" gets read more broadly or more narrowly than the question
it answers.

### Proposed outcome

- The list of the paragraph gains a last bullet: a concrete example or
  quote of the subject.
- A line after the list states that a reply answers only the question it
  was given, at that question's scope.

### Affected users and systems

- Every agent session, because `smith-guidance` is always loaded.

### Constraints

- Exactly the two additions; nothing else of the paragraph changes.
- "Ask one per turn" already covers one question per turn; it is not
  repeated.

### Open questions

- None.

### Out of scope

- The token budget of `smith-guidance`: it stays over 2,000 tokens, and no
  other text is cut to make room.

## 2026-12-13: decided rule texts

### Problem

Eight rules of `smith-guidance/SKILL.md` carry wording that was decided
and not yet applied: the single-source sentence ends "Otherwise it states
that no source was checked"; two clauses point to `smith-validation` from
an always-loaded file; "ExitPlanMode", "on Claude Code" and "the tool's
equivalent" name a harness in a skill that all harnesses load; "~5 turns"
and "Ask one per turn" are loose measures; "what you do" attributes
action to the assistant. One rule, about statements on rules and on
outside systems, has a decided text that the file does not carry.

### Proposed outcome

- The decided text of the source-statement rule replaces the bullet that
  starts "Treat what you will assert or propose as unverified".
- The last sentence of the current-practice bullet reads "When no source
  was checked, it says so".
- The two older clauses that end "load `@smith-validation/SKILL.md`
  first" are removed; the general sentence "A report gives its result with
  the method and coverage behind it" stays.
- Six decided rewrites are applied: the no-write-without-instruction
  bullet, the payload bullet, the decision-conditions lead-in, the
  "Ask or decide" bullet, the general-corrections lead-in and the
  reach-picks-the-place bullet.

### Affected users and systems

- Every agent session, because `smith-guidance` is always loaded.

### Constraints

- No harness name and no anthropomorphic wording in the rules.
- `smith-guidance` stays over its 2,000-token budget; no other text is cut
  to make room. Tokens are counted before and after (cl100k_base).
- Each rewrite was checked against `origin/main`: none of its meaning was
  carried by another rule.

### Open questions

- The "Related" list still names `@smith-validation/SKILL.md`; answered:
  the line stays, because the ruling removes the two clauses only.
- The bullet "Report done only after verification; flag empty results …"
  overlaps `smith-axiom-objective`; answered: the sentence moves to
  `smith-axiom-objective` in a later change and stays here until then.

### Out of scope

- The "Report done" bullet, which moves to `smith-axiom-objective` in a
  later change; the "Related" entry; every other rule of the file.

## 2026-12-13: the done-and-flag bullet leaves

### Problem

The bullet "Report done only after verification; flag empty results …" of
"Close gaps — don't just disclose them" states a criterion of when a
result shows done, which `smith-axiom-objective/SKILL.md` holds in its
section "Objective Specification".

### Proposed outcome

- The bullet is removed; nothing replaces it, and no pointer is added,
  because `smith-axiom-objective` is always loaded.
- The decision is
  `docs/smith-axiom-objective/adr/2026-12-13-done-and-flag-rule.md`; no
  ADR is written here because the removal is the same decision.

### Constraints

- `smith-guidance` stays over its 2,000-token budget; no other text is cut.
  Tokens are counted before and after (cl100k_base).

### Out of scope

- The two other bullets of "Close gaps — don't just disclose them", the
  "Related" entry for `smith-validation` and every other rule of the file.
