# Spec: fix-pattern limit in the rework census skill

Authoritative text: `smith-szz/SKILL.md`, section
"Definition". Authoritative code for the pattern:
`smith-szz/scripts/rework-census.mjs`.

## §pattern-limit-stated

**EARS**: The section "Definition" of `smith-szz/SKILL.md`
shall state that a fix whose subject does not match `--fix-pattern` is not
found, and that `share` can therefore be lower than the rework when the fix
subjects of a repository differ from the pattern.

**GWT**:
- Given `smith-szz/SKILL.md` after this change
- When a reader reads the bullets of "Definition"
- Then one bullet says a fix that does not match `--fix-pattern` is not found
  and `share` can be lower than the rework when subjects differ from the pattern

This is a wording requirement of a document; `plan.md` Proof lists the
commands that check it. No script behaviour changes, so no test of the census
carries it.

## §no-example-in-skill

**EARS**: The sentence of §pattern-limit-stated shall name no repository, no
figure and no commit.

**GWT**:
- Given the bullet of §pattern-limit-stated
- When a reader looks for a repository name, a number or a commit hash in it
- Then there is none

# Spec (2026-12-08): rename to smith-szz

Authoritative text: `smith-szz/SKILL.md`, `smith-maintainability/SKILL.md`.
Decision: `docs/smith-szz/adr/2026-12-08-szz-name.md`.

## §renamed

**EARS**: The skill shall live in the folder `smith-szz/` and its `name`
field shall be `smith-szz`; no folder `smith-maintainability-rework/` shall
exist, and its test and document folders shall be `tests/smith-szz/` and
`docs/smith-szz/`.

**GWT**:
- Given the tree after this change
- When the `name` of `smith-szz/SKILL.md` is compared with its folder name
- Then both are `smith-szz`, and `git ls-files | grep smith-maintainability-rework`
  prints nothing

## §census-runs

**EARS**: The census test shall pass at `tests/smith-szz/scripts/rework-census.sh`
against `smith-szz/scripts/rework-census.mjs`.

**GWT**:
- Given the moved test and script
- When `sh tests/smith-szz/scripts/rework-census.sh` runs
- Then it prints `PASS: rework-census` and exits 0

## §not-a-member

**EARS**: `smith-szz/SKILL.md` shall not call the skill a member of
`smith-maintainability`, and `smith-maintainability/SKILL.md` shall have no
"Members" section and shall list `smith-szz` under "Related".

**GWT**:
- Given the two files after this change
- When a reader looks for the word "member" in `smith-szz/SKILL.md`, and for
  a heading "Members" in `smith-maintainability/SKILL.md`
- Then there is none of either, and "Related" of `smith-maintainability`
  names `@smith-szz/SKILL.md`

## §pointers-follow

**EARS**: Every current pointer to the old name shall name `smith-szz`.

**GWT**:
- Given the tracked files after this change
- When `git grep -n smith-maintainability-rework` runs
- Then it prints nothing outside `docs/smith-szz/`, and inside it only the
  commit subjects of the earlier layers in the two `plan.md` files and the
  lines of the rename's own documents (this spec, `intent.md`, `plan.md` and
  the ADR) that name the old name to describe the rename
