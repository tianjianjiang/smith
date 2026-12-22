#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../tools/test/helpers/scratch.sh"
ROOT="$(cd "$HERE/.." && pwd)"
FILE="${LICENSE_FILE:-$ROOT/LICENSE}"
fail() { echo "FAIL: $1"; exit 1; }

# §file-exists
[ -f "$FILE" ] || fail "LICENSE does not exist at the repository root"

# §placeholders-filled
grep -q '\[year\]' "$FILE" && fail "LICENSE still holds the placeholder [year]"
grep -q '\[fullname\]' "$FILE" && fail "LICENSE still holds the placeholder [fullname]"
grep -q -E '^Copyright \(c\) .*\[' "$FILE" && fail "the copyright line holds a bracketed placeholder"
[ "$(grep -c -E '^Copyright \(c\) [0-9]{4} [^ ]' "$FILE")" = 1 ] || fail "LICENSE must hold exactly one line Copyright (c) «year» «holder»"

# §matches-template
if command -v gh > /dev/null 2>&1; then
  SCRATCH="$(scratch_folder)" || fail "mktemp"
  if gh api licenses/mit --jq .body > "$SCRATCH/template" 2> "$SCRATCH/gh-error"; then
    sed -E 's/^Copyright \(c\) [0-9]{4} .+$/Copyright (c) [year] [fullname]/' "$FILE" > "$SCRATCH/file-rest"
    cp "$SCRATCH/template" "$SCRATCH/template-rest"
    grep -q '^Copyright (c) \[year\] \[fullname\]$' "$SCRATCH/template" || fail "the template no longer has the line Copyright (c) [year] [fullname]"
    cmp -s "$SCRATCH/template-rest" "$SCRATCH/file-rest" || fail "LICENSE differs from GitHub's MIT template beyond the one copyright line: $(diff "$SCRATCH/template-rest" "$SCRATCH/file-rest" | head -5)"
  else
    echo "SKIP: template comparison, gh could not reach GitHub"
  fi
else
  echo "SKIP: template comparison, gh is not on PATH"
fi
echo "PASS: LICENSE"
