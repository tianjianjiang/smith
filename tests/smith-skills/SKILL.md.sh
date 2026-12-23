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

echo "PASS: skill-script-paths"
