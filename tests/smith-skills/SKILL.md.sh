#!/bin/sh
# No skill or script runs a script of a skill through a profile's skills folder.
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
fail() { echo "FAIL: skill-script-paths: $1"; exit 1; }

# A path inside a profile's skills folder: through the config folder variable,
# through .claude, or through a variable that holds that folder.
PROFILE_PATH='(\.claude|\})/skills/smith-[a-z-]+/(scripts|references)/|\}/skills"'
FILES="$(git -C "$ROOT" ls-files -- . ':!docs' ':!tests' ':!tools' ':!evals' ':!.deprecated')" \
  || fail "git could not list the tracked files"
hits=""
for file in $FILES; do
  [ -f "$ROOT/$file" ] || continue
  found="$(grep -n -E -- "$PROFILE_PATH" "$ROOT/$file" 2> /dev/null | sed "s|^|$file:|")"
  [ -z "$found" ] || hits="$hits$found
"
done
[ -z "$hits" ] || fail "these lines run or read a skill through a profile's skills folder:
$hits"

# §no-home-link: no skill, script or guide needs a ~/.smith link
HOME_LINK='(~|\$HOME|\$\{HOME\})/\.smith'
hits="$(git -C "$ROOT" grep -n -E "$HOME_LINK" -- . ':!docs' ':!tests' ':!tools' ':!evals' ':!.deprecated')"
[ -z "$hits" ] || fail "these lines need a ~/.smith link:
$hits"
printf 'run ~/.smith/x\nrun $HOME/.smith/x\n' | grep -c -E "$HOME_LINK" | grep -q '^2$' || fail "the search for ~/.smith finds nothing"

# §skill-authoring: the author of a new skill is told to add its link in skills/
grep -q 'Add the link `skills/«name»`' "$ROOT/smith-skills/SKILL.md" \
  || fail "smith-skills/SKILL.md does not tell the author of a new skill to add its link in skills/"
grep -q 'link in `skills/` is removed' "$ROOT/.deprecated/README.md" \
  || fail ".deprecated/README.md does not say that the link in skills/ goes when a skill is retired"

echo "PASS: skill-script-paths"
