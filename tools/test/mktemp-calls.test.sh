#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/helpers/scratch.sh"
ROOT="${MKTEMP_CALLS_ROOT:-$(unset GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR; git -C "$HERE" rev-parse --show-toplevel)}" || { echo "FAIL: setup: no checkout around $HERE"; exit 2; }
ALLOWLIST="${MKTEMP_CALLS_ALLOWLIST:-$HERE/mktemp-calls.allowlist}"
BARE='(^|[^A-Za-z0-9_./-])mktemp([[:space:]]+-[A-Za-z]+([[:space:]]+[^-[:space:]"'"'"'$)`;|&][^[:space:]"'"'"'$)`;|&]*)?)*[[:space:]]*($|[)`;|&]|[[:space:]]+[0-9]?>)'

failures=0
fail() { echo "FAIL: $1"; failures=$((failures + 1)); }

bare_calls() (
  git -C "$1" ls-files -z -- 'tests/*' 'tools/test/*' '*.test.sh' | tr '\0' '\n' | while IFS= read -r path; do
    [ -f "$1/$path" ] || continue
    case "$path" in
      *.sh | *.bash) ;;
      *.mjs | *.js | *.cjs | *.json | *.tsv | *.md | *.txt | *.allowlist) continue ;;
      *) [ "$(head -c 2 "$1/$path" 2>/dev/null)" = '#!' ] || continue ;;
    esac
    hits=$(grep -naE -e "$BARE" "$1/$path")
    if [ "$?" -gt 1 ]; then
      printf '%s\t0:grep could not read this file, so it was not scanned\n' "$path"
      continue
    fi
    [ -n "$hits" ] || continue
    printf '%s\n' "$hits" | while IFS= read -r hit; do
      printf '%s\t%s\n' "$path" "$hit"
    done
  done
)

judge() {
  awk -F '\t' -v allowlist="$1" '
    BEGIN {
      while ((status = (getline line < allowlist)) > 0) {
        number += 1
        if (line == "" || substr(line, 1, 1) == "#") continue
        fields = split(line, field, "\t")
        if (fields != 3 || field[1] == "" || field[2] == "" || field[3] == "") {
          print "MALFORMED allowlist line " number ": " line
          continue
        }
        entries += 1
        file[entries] = field[1]; text[entries] = field[2]; uses[entries] = 0
      }
      if (status < 0) print "UNREADABLE allowlist: " allowlist
    }
    {
      path = $1
      rest = substr($0, length(path) + 2)
      covered = 0
      for (entry = 1; entry <= entries; entry += 1) {
        if (file[entry] == path && index(rest, text[entry]) > 0) {
          uses[entry] += 1
          covered = 1
        }
      }
      if (!covered) print "UNALLOWED " path ":" rest
      hits += 1
    }
    END {
      for (entry = 1; entry <= entries; entry += 1) {
        if (uses[entry] == 0) print "STALE allowlist entry: " file[entry] "\t" text[entry]
        if (uses[entry] > 1) print "AMBIGUOUS allowlist entry matches " uses[entry] " lines: " file[entry] "\t" text[entry]
      }
      print "HITS " hits + 0
    }
  ' "$2"
}

SCRATCH="$(scratch_folder)" || { echo "FAIL: setup: no scratch folder"; exit 2; }

planted_repo() {
  repo="$SCRATCH/$1"
  mkdir -p "$repo/tests" && git -C "$repo" init -q || { echo "FAIL: setup: git init $repo"; exit 2; }
  printf '#!/bin/sh\n%s\n' "$2" > "$repo/tests/a.sh"
  git -C "$repo" add -A || { echo "FAIL: setup: git add in $repo"; exit 2; }
}

FIXTURES="$HERE/fixtures/mktemp-calls"
TAB="$(printf '\t')"
planted_cases=0
while IFS="$TAB" read -r expectation name content; do
  planted_cases=$((planted_cases + 1))
  planted_repo "$name" "$content"
  case "$expectation" in
    caught) bare_calls "$SCRATCH/$name" | grep -q . || fail "a bare call must be caught: $name, $content" ;;
    ignored) bare_calls "$SCRATCH/$name" | grep -q . && fail "a line must not count as a bare call: $name, $content" ;;
    *) fail "unknown expectation in $FIXTURES/planted.tsv: $expectation" ;;
  esac
done < "$FIXTURES/planted.tsv"
[ "$planted_cases" -gt 0 ] || fail "no planted case was read from $FIXTURES/planted.tsv"

planted_repo stale 'TMPD="$(scratch_folder)"'
printf 'tests/a.sh\tmktemp -d\ta call that no longer exists\n' > "$SCRATCH/stale.allowlist"
bare_calls "$SCRATCH/stale" | judge "$SCRATCH/stale.allowlist" - | grep -q '^STALE ' || fail "an allowlist entry that matches no bare call must be reported stale"
printf 'tests/a.sh\tmktemp -d\n' > "$SCRATCH/malformed.allowlist"
judge "$SCRATCH/malformed.allowlist" /dev/null | grep -q '^MALFORMED ' || fail "an allowlist line without a reason must be reported malformed"
judge "$SCRATCH/absent.allowlist" /dev/null | grep -q '^UNREADABLE ' || fail "an allowlist that cannot be read must be reported unreadable, not taken as empty"

if [ -z "$MKTEMP_CALLS_ROOT" ]; then
  planted_repo uncovered "$(awk -F '\t' '$2 == "folder" { print $3 }' "$FIXTURES/planted.tsv")"
  MKTEMP_CALLS_ROOT="$SCRATCH/uncovered" MKTEMP_CALLS_ALLOWLIST=/dev/null sh "$HERE/mktemp-calls.test.sh" > "$SCRATCH/uncovered.out" 2>&1 &&
    fail "a checkout with a bare call the allowlist does not cover must make the check exit non-zero"
  grep -q '^FAIL: UNALLOWED tests/a.sh:' "$SCRATCH/uncovered.out" || fail "an uncovered bare call must be named: $(cat "$SCRATCH/uncovered.out")"
fi

bare_calls "$ROOT" > "$SCRATCH/checkout.hits"
judge "$ALLOWLIST" "$SCRATCH/checkout.hits" > "$SCRATCH/verdicts"
while IFS= read -r verdict; do
  case "$verdict" in
    HITS*) allowed=${verdict#HITS } ;;
    *) fail "$verdict" ;;
  esac
done < "$SCRATCH/verdicts"

if [ "$failures" -gt 0 ]; then
  echo "mktemp-calls: $failures problem(s); a test or test tool makes a scratch folder or file with scratch_folder or scratch_file from tools/test/helpers/scratch.sh, or with an explicit template under TMPDIR"
  exit 1
fi
echo "mktemp-calls: PASS (${allowed:-0} allowlisted lines)"
