# Plan: smith-principles entry form (from intent.md)

> Where this plan and `spec.md` disagree, `spec.md` wins and this file is
> corrected in the same commit.

## Files that change

- `smith-principles/SKILL.md`: the "Critical Rules" take the three-part form.
- `smith-principles/references/SOURCES.md`: Lehtinen 2023 for SINE;
  Meyer, Larman and Martin for Open/Closed; Martin for Interface
  Segregation and Dependency Inversion.
- `smith-design/SKILL.md`: the SOLID list of "Before You Finish" becomes a
  reference to `smith-principles/SKILL.md`; plan, spec and intent for this
  step are in `docs/smith-design/`.
- `docs/smith-principles/`: these documents and `adr/`.

## Order of work

A stack of two pull requests, bottom-up:

1. Pull request one, rules and sources of `smith-principles`:
   1. `docs(smith-principles): add intent, spec, plan and ADRs for entry form`.
   2. `docs(smith-principles): give each principle a check and a limit`:
      `SKILL.md` and `references/SOURCES.md` together, because the sources
      back the rule text.
2. Pull request two, SOLID has one home:
   1. `docs(smith-design): add intent, spec and plan for SOLID reference`.
   2. `docs(smith-design): refer to smith-principles for SOLID`.

## Risks

- The text was adopted under a standing answer; the three ADRs became
  `accepted` on 2026-12-13.
- The skill is always loaded, so growth costs tokens in every session; the
  Checks are one line each.
- No test compares document wording. The Proof commands below are the
  checks until a verify tool for wording exists.
- A later change to an anchored section changes its hash; this change
  edits none (`smith-principles` and `smith-design` hold no anchors).

## Proof

Run from the repository root.

- `git grep -c '^  - Check:' smith-principles/SKILL.md` prints `12`.
- `awk '/^## Critical Rules/{f=1;next} /^## /{f=0} f&&/^- /' smith-principles/SKILL.md | wc -l`
  prints `12`.
- `tr -s ' \n' ' ' < smith-principles/SKILL.md | grep -c 'new behavior is added through a new module or extension point; a change to an existing module keeps the interface its clients use'`
  prints `1` (the Check wraps over two lines).
- `git grep -c -i -e 'defect' -e 'bug' smith-principles/SKILL.md` prints
  nothing and exits 1.
- `git grep -c 'no item in two groups' smith-principles/SKILL.md` prints `1`.
- `git grep -c 'each part can be changed without changing the parts around it' smith-principles/SKILL.md`
  prints `1`.
- `awk '/^## Critical Rules/{f=1;next} /^## /{f=0} f' smith-principles/SKILL.md | grep -c -i -e choose -e chosen -e seems -e 'e\.g\.'`
  prints `0`.
- `git grep -c -e Lehtinen -e Meyer -e Larman smith-principles/references/SOURCES.md`
  prints a count of at least `3`; `git grep -c "repository's own" smith-principles/references/SOURCES.md`
  exits 1.
- `git grep -c -e 'Open-Closed Principle' -e 'Interface Segregation Principle' -e 'Dependency Inversion Principle' smith-principles/references/SOURCES.md`
  prints at least `3`.
- `git grep -c '@smith-principles/SKILL.md' smith-design/SKILL.md` prints at
  least `1`; `git grep -c -e 'Apply Single Responsibility' -e 'Prefer small, focused interfaces' smith-design/SKILL.md`
  exits 1.
- `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.

## Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.

## 2026-12-13: confirmed decisions, no "choose"

### Files that change

- `smith-principles/SKILL.md`: the description and "Before You Finish".
- `docs/smith-principles/adr/2026-11-27-principle-entry-form.md`,
  `2026-11-27-solid-one-home.md`, `2026-11-28-open-closed-check.md`:
  `status: accepted`. `docs/smith-principles/`: these documents.

### Order of work

1. `docs(smith-principles): add intent, spec and plan for no choose`.
2. The change, in the commit shared with the other two skills
   (`docs(skills): apply decided rule texts to always-loaded skills`).

### Risks

- The skill grows four tokens (768 to 772, cl100k_base).

### Proof

1. `git grep -c -i 'choos' -- smith-principles/SKILL.md` prints nothing and
   exits 1 ("no choose").
2. `git grep -c -F -e 'listing candidate approaches' -e 'list candidate approaches and pick the simplest' -- smith-principles/SKILL.md`
   prints `2`.
3. `git grep -c '^status: accepted' -- docs/smith-principles/adr` prints
   `1` for each of the three records; `git grep -c '^status: proposed' -- docs/smith-principles/adr`
   prints nothing.
4. test "$(uv run --with tiktoken python -c "import tiktoken;print(len(tiktoken.get_encoding('cl100k_base').encode(open('smith-principles/SKILL.md').read())))")" = 772 exits 0.
5. `sh smith-axiom-identifier/scripts/verify-anchors.sh` exits 0.

### Definition of done

Checked for every change of this repository:

- Quality gates of `smith-dev` "Pre-PR Quality Gates" pass.
- `/smith-preflight` returns GO (`smith-preflight/SKILL.md`).
- `/smith-review` converges with no Critical or Required finding
  (`smith-review/SKILL.md`).
- Commit, branch and pull request text follow `smith-style` and
  `smith-git`, and `smith-secret-guard-local` finds nothing.
