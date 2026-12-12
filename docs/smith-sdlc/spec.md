# smith-sdlc intent.md rule — Spec (the contract)

> The why is in `intent.md`; the decision is in `adr/`; the order of work
> and the commands that check each scenario are in `plan.md`. The rule sits
> in "Stage 1: Plan — intent.md" of `smith-sdlc/SKILL.md`.

EARS is Easy Approach to Requirements Syntax; GWT is Given-When-Then.

## §no-technical-detail

**EARS**: The Stage 1 section of `smith-sdlc/SKILL.md` shall state that
`intent.md` states the problem, the outcome and their limits in the words
of the people affected, and names no file, code, command or mechanism.

**GWT**:
- Given `smith-sdlc/SKILL.md`
- When the Stage 1 section is read
- Then it holds the sentence "`intent.md` states the problem, the outcome
  and their limits in the words of the people affected; it names no file,
  code, command or mechanism."

## §where-detail-goes

**EARS**: The Stage 1 section shall state where the excluded content goes:
evidence to a regression test or an evaluation, design to `spec.md`.

**GWT**:
- Given the Stage 1 section
- When it is read after the sentence of §no-technical-detail
- Then the next sentence is "Evidence goes to a regression test or an
  evaluation; design goes to `spec.md`."

## §rule-is-general

**EARS**: The rule shall contain no parenthetical list of examples.

**GWT**:
- Given the two sentences of the rule
- When they are searched for an opening parenthesis
- Then none is found

## §rest-unchanged

**EARS**: While the change is applied, the diff of `smith-sdlc/SKILL.md`
shall touch only the first paragraph of Stage 1, and the one line it
removes shall be the line that the rule's first words re-wrap.

**GWT**:
- Given the change against `origin/main`
- When the diff of `smith-sdlc/SKILL.md` is counted
- Then it shows 4 added lines and 1 removed line, all inside the first
  paragraph of Stage 1

## 2026-12-10: the home of intent.md is the mirrored path

### §intent-home

**EARS**: The Stage 1 section of `smith-sdlc/SKILL.md` shall state that the
home of `intent.md` is `docs/«mirrored path»/`, the mirrored path of its
subject.

**GWT**:
- Given `smith-sdlc/SKILL.md`
- When the Stage 1 section is read
- Then it holds the sentence "Home: `docs/«mirrored path»/`, the subject's
  repository path mirrored under `docs/`, which also holds the subject's
  `spec.md`, `plan.md` and `adr/`."

### §no-other-home

**EARS**: The Stage 1 section shall not name an `intent/` folder, a
directory in a monorepo or a dedicated intent repository as the home of
`intent.md`.

**GWT**:
- Given `smith-sdlc/SKILL.md`
- When it is searched for "intent/` folder", "monorepo" and "intent repo"
- Then none is found

## 2026-12-11: the general concepts of "done" map to the SDLC files

### §objective-mapping

**EARS**: `smith-sdlc/SKILL.md` shall carry a pointer to the "Objective Specification" anchor of `smith-axiom-objective` and shall say that the shared objective specification is the `plan.md` section "Definition of done" naming its sources, that a work item's own criteria are the success criteria of `intent.md` and the EARS requirements with their Given-When-Then acceptance scenarios in `spec.md`, that `plan.md` "Proof" shows them met, and that an ADR records a decision and not a criterion.

**GWT**:
- Given `smith-sdlc/SKILL.md`
- When `sh smith-axiom-identifier/scripts/verify-anchors.sh` runs and the section "Objective Specification in the Chain" is read
- Then it reports 0 problems and the section holds the four statements

### §plan-headings

**EARS**: The sentence of Stage 3 that names the `plan.md` template headings shall list "Definition of done" as smith's addition, and `references/PLAYBOOK.md` shall say so after the template.

**GWT**:
- Given `smith-sdlc/SKILL.md` and `smith-sdlc/references/PLAYBOOK.md`
- When `git grep -n "Definition of done" -- smith-sdlc` runs
- Then it prints two lines: the Stage 3 sentence and the PLAYBOOK note (the bullet of the section "Objective Specification in the Chain" wraps inside the phrase and is not matched)
