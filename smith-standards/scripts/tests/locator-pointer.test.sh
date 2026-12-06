#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$HERE/../../.."
SKILL="$ROOT/smith-standards/SKILL.md"
NOTICE='Pointers in this file need the smith-axiom skills; if one is not loaded, stop and ask the user.'
POINTER='@smith-axiom-identifier/SKILL.md#locator-v'

failures=0
fail() { echo "FAIL: $1"; failures=$((failures + 1)); }

notice_count="$(grep -c -x -F -- "$NOTICE" "$SKILL")"
[ "$notice_count" = 1 ] || fail "pointer notice occurs $notice_count times, expected once"

notice_line="$(grep -n -x -F -- "$NOTICE" "$SKILL" | head -1 | cut -d: -f1)"
pointer_line="$(grep -n -F -- "$POINTER" "$SKILL" | head -1 | cut -d: -f1)"
[ -n "$pointer_line" ] || fail "no pointer to the locator anchor"
if [ -n "$notice_line" ] && [ -n "$pointer_line" ]; then
  [ "$notice_line" -lt "$pointer_line" ] || fail "pointer notice is not above the first pointer"
fi

bullet="$(awk '
  /^- Name any referenced work in full on first use/ { inside = 1; print; next }
  inside && /^- / { exit }
  inside { print }
' "$SKILL" | tr '\n' ' ' | sed 's/  */ /g')"
[ -n "$bullet" ] || fail "no bullet 'Name any referenced work in full on first use'"
case "$bullet" in *"$POINTER"*) ;; *) fail "the bullet holds no pointer to the locator anchor" ;; esac
for phrase in 'a URL or a file path only' 'no date and no issue'; do
  case "$bullet" in *"$phrase"*) fail "the bullet still restates '$phrase'" ;; esac
done

sh "$ROOT/smith-axiom-identifier/scripts/verify-anchors.sh" "$ROOT" >/dev/null 2>&1 \
  || fail "verify-anchors.sh reports a problem"

[ "$failures" = 0 ] && echo "PASS: locator-pointer" || exit 1
