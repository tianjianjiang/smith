#!/bin/sh
# Makes FOLDER a git checkout that holds one smith-axiom skill with one anchor.
# valid: the anchor matches its section. stale: the section changed after the
# anchor was written, so the check reports that the anchor does not match.
HERE="$(cd "$(dirname "$0")" && pwd)"
CHECK="$HERE/../../../smith-axiom-identifier/scripts/verify-anchors.sh"

usage() {
  echo "usage: sh anchor-fixture.sh FOLDER valid|stale" >&2
  exit 2
}

[ "$#" = 2 ] || usage
case "$2" in
  valid | stale) ;;
  *) usage ;;
esac
folder="$1"
kind="$2"

mkdir -p "$folder/smith-axiom-demo" || exit 1
git -C "$folder" init -q || exit 1
printf '%s\n' '# Agents' '' '**Always loaded:** @smith-axiom-demo/SKILL.md' > "$folder/AGENTS.md" || exit 1
skill="$folder/smith-axiom-demo/SKILL.md"
printf '%s\n' '---' 'name: smith-axiom-demo' 'description: Demo axiom skill. Use when testing.' '---' '' '# Demo' '' '## Term' '' 'A term means one thing.' > "$skill" || exit 1
line="$(grep -n '^## Term$' "$skill" | cut -d: -f1)"
hash="$(sh "$CHECK" --hash "$skill" "$line")" || exit 1
awk -v line="$line" -v id="term-v1.0.0-sha256-$hash" 'NR == line { print "<a name=\"" id "\"></a>" } { print }' "$skill" > "$skill.new" || exit 1
mv "$skill.new" "$skill" || exit 1
if [ "$kind" = stale ]; then
  printf '%s\n' 'A term now means another thing.' >> "$skill" || exit 1
fi
git -C "$folder" add -A || exit 1
git -C "$folder" -c user.name=Fixture -c user.email=fixture@example.invalid -c commit.gpgsign=false commit -q -m fixture || exit 1
