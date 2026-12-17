#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$HERE/../../../.."
MODULE="$ROOT/smith-removal/scripts/lib/erasing-commands.mjs"
CASES="$ROOT/tools/test/fixtures/smith-ctx-claude/scripts/erase-guard/commands.tsv"
DEEP_CASES="$ROOT/tools/test/fixtures/smith-ctx-claude/scripts/erase-guard/deeply-wrapped.tsv"
TAB="$(printf '\t')"

fail() { echo "FAIL: $1"; exit 1; }

[ -f "$MODULE" ] || fail "smith-removal/scripts/lib/erasing-commands.mjs does not exist"

# verdict COMMAND: prints "none" or the JSON of the verdict
verdict() {
  node --input-type=module -e "
    import { judgeErasure } from '$MODULE';
    const verdict = judgeErasure(process.argv[1]);
    console.log(verdict === null ? 'none' : JSON.stringify(verdict));
  " "$1"
}

with_newlines() { printf '%s' "$1" | awk '{ gsub(/<NL>/, "\n"); printf "%s", $0 }'; }
wrapped_too_deeply() {
  wrapped="$1"
  for level in 1 2 3 4 5 6 7 8 9 10; do wrapped="sh -c \"$(printf '%s' "$wrapped" | sed 's/\\/\\\\/g; s/"/\\"/g')\""; done
  printf '%s' "$wrapped"
}

# §verdict
PROGRAM=r; PROGRAM="${PROGRAM}m"
out=$(verdict "$PROGRAM -rf build") || fail "the module crashed on a plain erase"
printf '%s' "$out" | grep -q "\"erasures\":\[\"$PROGRAM\"\]" || fail "erasures must hold the program: $out"
printf '%s' "$out" | grep -qF "erase-guard: $PROGRAM erases files" || fail "the reason must start with the program: $out"
printf '%s' "$out" | grep -qF '/usr/bin/trash' || fail "the reason must name the Trash: $out"
printf '%s' "$out" | grep -qF 'mktemp -d' || fail "the reason must name mktemp -d: $out"

# §same-cases
denied=0
allowed=0
while IFS="$TAB" read -r expectation name command label; do
  case "$expectation" in '' | '#'*) continue ;; esac
  out=$(verdict "$(with_newlines "$command")") || fail "$name: the module crashed"
  case "$expectation" in
    deny)
      denied=$((denied + 1))
      [ "$out" != none ] || fail "$name: expected a verdict for: $command"
      if [ -n "$label" ]; then
        printf '%s' "$out" | grep -qF "erase-guard: $label erases" || fail "$name: the reason must name $label, got: $out"
      fi
      ;;
    allow)
      allowed=$((allowed + 1))
      [ "$out" = none ] || fail "$name: expected none for: $command, got: $out"
      ;;
    *) fail "unknown expectation: $expectation" ;;
  esac
done < "$CASES"
[ "$denied" -gt 0 ] && [ "$allowed" -gt 0 ] || fail "no deny or no allow case was read"

# §too-deep
while IFS="$TAB" read -r expectation name command; do
  case "$expectation" in
    deep-deny)
      out=$(verdict "$(wrapped_too_deeply "$command")") || fail "$name: the module crashed"
      printf '%s' "$out" | grep -qF 'too deeply' || fail "$name: expected a too-deeply verdict, got: $out"
      ;;
    deep-allow)
      out=$(verdict "$(wrapped_too_deeply "$command")") || fail "$name: the module crashed"
      [ "$out" = none ] || fail "$name: expected none, got: $out"
      ;;
  esac
done < "$DEEP_CASES"

# §too-deep-quoted: the fallback reads the command with its quotes removed
WRAPPERS_EIGHT="env env env env env env env"
for head in "exec" "timeout 5" "gtimeout 5" "env"; do
  out=$(verdict "$head $WRAPPERS_EIGHT env git re\"\"set --hard") || fail "the module crashed on a quote-spelled command behind $head"
  printf '%s' "$out" | grep -qF 'too deeply' || fail "a quote-spelled command behind $head and eight wrappers must get the too-deeply verdict, got: $out"
done
out=$(verdict "exec $WRAPPERS_EIGHT env echo he\"\"llo") || fail "the module crashed on a quote-spelled word"
[ "$out" = none ] || fail "a quote-spelled word that names no eraser stays allowed, got: $out"

# §not-a-command
for argument in undefined 42 null; do
  out=$(node --input-type=module -e "
    import { judgeErasure } from '$MODULE';
    const verdict = judgeErasure($argument);
    console.log(verdict === null ? 'none' : 'verdict');
  ") || fail "the module crashed on $argument"
  [ "$out" = none ] || fail "$argument must give none, got: $out"
done
out=$(verdict '') || fail "the module crashed on an empty command"
[ "$out" = none ] || fail "an empty command must give none, got: $out"

# §no-harness
if grep -nE 'smith-ctx-claude|permissionDecision|[.]claude|CLAUDE_(CONFIG|PROJECT)' "$MODULE" > /dev/null; then fail "the module names Claude Code"; fi

echo "PASS: erasing-commands"
