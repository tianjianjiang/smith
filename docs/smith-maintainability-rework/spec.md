# Spec: fix-pattern limit in the rework census skill

Authoritative text: `smith-maintainability-rework/SKILL.md`, section
"Definition". Authoritative code for the pattern:
`smith-maintainability-rework/scripts/rework-census.mjs`.

## §pattern-limit-stated

**EARS**: The section "Definition" of `smith-maintainability-rework/SKILL.md`
shall state that a fix whose subject does not match `--fix-pattern` is not
found, and that `share` can therefore be lower than the rework when the fix
subjects of a repository differ from the pattern.

**GWT**:
- Given `smith-maintainability-rework/SKILL.md` after this change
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
