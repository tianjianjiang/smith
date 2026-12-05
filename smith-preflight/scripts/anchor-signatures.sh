#!/bin/sh
verdict() {
  printf 'anchor-signatures %s\n' "$1"
}
first_line() {
  printf '%s\n' "$1" | sed -n '/./{p;q;}'
}
ROOT="$(git rev-parse --show-toplevel 2>&1)" || {
  verdict "FAIL:$(first_line "$ROOT")"
  exit 1
}
CHECK="$ROOT/smith-axiom-identifier/scripts/verify-anchors.sh"
if [ ! -f "$CHECK" ]; then
  verdict "N/A:no-check-script"
  exit 0
fi
output="$(sh "$CHECK" --signatures "$ROOT" 2>&1)"
status=$?
if [ "$status" = 0 ]; then
  verdict PASS
  exit 0
fi
problem="$(first_line "$output")"
verdict "FAIL:${problem:-verify-anchors.sh exited $status with no output}"
exit 1
