#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$HERE/../../.."
SKILLS="$ROOT/smith-skills/SKILL.md"
HEADING='## Critical Rules'

failures=0
fail() { echo "FAIL: $1"; failures=$((failures + 1)); }

flattened_section() {
  awk -v start="$2" '
    $0 == start { inside = 1; next }
    inside && /^## / { exit }
    inside { print }
  ' "$1" | tr '\n' ' ' | sed 's/  */ /g'
}
has() { printf '%s\n' "$1" | grep -q -F -- "$2"; }

RULES="$(flattened_section "$SKILLS" "$HEADING")"
[ -n "$RULES" ] || fail "smith-skills/SKILL.md has no '$HEADING' section"

for phrase in \
  'Keep each smith skill atomic' \
  'one concern that one role asks to change' \
  'one trigger in its `description`' \
  'usable when invoked alone' \
  'A second "Use when" that a reader could want without the first means a second skill' \
  'Name skills hierarchically, general to specific' \
  '`smith-«family»-«member»[-«variant»]`' \
  'folders stay flat because `name` must match the directory' \
  "A family's root skill exists only when it holds knowledge its members share" \
  'members point to it instead of restating it' \
  'Applies to skills created or edited from now on' \
  'split or renamed only when a change touches them'
do
  has "$RULES" "$phrase" || fail "'$HEADING' lacks '$phrase'"
done

for dir in "$ROOT"/smith-*/; do
  name="$(basename "$dir")"
  [ -f "$dir/SKILL.md" ] || continue
  declared="$(awk '/^name:/ { print $2; exit }' "$dir/SKILL.md")"
  [ "$declared" = "$name" ] || fail "$name/SKILL.md declares name '$declared'; flat folders need name = directory"
done

[ "$failures" = 0 ] && echo "PASS: atomic-hierarchical-names" || exit 1
