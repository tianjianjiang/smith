#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$HERE/../../../.."
MODULE="$ROOT/smith-git/scripts/lib/incomplete-heredocs.mjs"
. "$ROOT/tools/test/helpers/scratch.sh"
CASES="$ROOT/tools/test/fixtures/smith-git/scripts/lib/incomplete-heredocs/commands.tsv"
TAB="$(printf '\t')"
. "$ROOT/tools/test/helpers/heredoc-cases.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$MODULE" ] || fail "smith-git/scripts/lib/incomplete-heredocs.mjs does not exist"

# verdict COMMAND: prints "none" or the JSON of the verdict
verdict() {
  node --input-type=module -e "
    import { judgeHeredocs } from '$MODULE';
    const verdict = judgeHeredocs(process.argv[1]);
    console.log(verdict === null ? 'none' : JSON.stringify(verdict));
  " "$1"
}

# §cases: every case of the table
denied=0
allowed=0
while IFS="$TAB" read -r expectation name command; do
  case "$expectation" in '' | '#'*) continue ;; esac
  out=$(verdict "$(heredoc_command "$command")") || fail "$name: the core crashed"
  case "$expectation" in
    allow) allowed=$((allowed + 1)); [ "$out" = none ] || fail "$name: expected no verdict, got: $out" ;;
    deny-empty)
      denied=$((denied + 1))
      printf '%s' "$out" | grep -q 'has an empty heredoc' || fail "$name: expected the empty-heredoc reason, got: $out" ;;
    deny-unterminated)
      denied=$((denied + 1))
      printf '%s' "$out" | grep -q 'never appears, so the rest of the command becomes its body' || fail "$name: expected the unterminated reason, got: $out" ;;
  esac
done < "$CASES"
[ "$denied" -gt 0 ] && [ "$allowed" -gt 0 ] || fail "no case was read from $CASES"

# §reason: the exact texts, with the delimiter named
out=$(verdict "$(heredoc_command 'cat > f.md <<EOF<NL>EOF')")
EMPTY="heredoc-guard: this command has an empty heredoc (EOF): the lines between \`<<EOF\` and its terminator hold nothing, so the command succeeds and writes nothing. Write the body, or write the file with the file tool."
[ "$(printf '%s' "$out" | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>console.log(JSON.parse(s).reason))')" = "$EMPTY" ] || fail "empty reason differs: $out"
out=$(verdict "$(heredoc_command "python3 - <<'X'<NL>print(1)")")
OPEN="heredoc-guard: this command has a heredoc (X) whose terminator line \`X\` never appears, so the rest of the command becomes its body. Add the terminator line after the body, or write the file with the file tool."
[ "$(printf '%s' "$out" | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>console.log(JSON.parse(s).reason))')" = "$OPEN" ] || fail "unterminated reason differs: $out"

# §findings: a delimiter is named once; two findings are joined
out=$(verdict "$(heredoc_command 'x=$(cat <<EOF<NL>EOF<NL>)')")
[ "$(printf '%s' "$out" | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>console.log(JSON.parse(s).findings.length))')" = 1 ] || fail "a heredoc in a substitution must give one finding: $out"
out=$(verdict "$(heredoc_command 'cat <<A<NL>A<NL>cat <<B<NL>text')")
[ "$(printf '%s' "$out" | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>console.log(JSON.parse(s).findings.length))')" = 2 ] || fail "two bad heredocs must give two findings: $out"

# §input: not a command
for input in '' ; do
  [ "$(verdict "$input")" = none ] || fail "an empty command has no verdict"
done
out=$(node --input-type=module -e "
  import { judgeHeredocs } from '$MODULE';
  console.log([undefined, null, 42, {}].map((value) => judgeHeredocs(value)).join(','));
") || fail "the core crashed on a non-string"
[ "$out" = ",,," ] || fail "a non-string has no verdict: $out"

# §shell: what bash does with an unterminated heredoc when the command is one argument and stdin is closed
OUT="$(scratch_folder)" || fail "mktemp"
bash -c 'cat <<EOF
body line' < /dev/null > "$OUT/stdout" 2> "$OUT/stderr"
[ "$?" = 0 ] || fail "bash must run an unterminated heredoc to the end of the command"
grep -q 'here-document at line 1 delimited by end-of-file (wanted `EOF'"'"')' "$OUT/stderr" || fail "bash must warn about the end of file: $(cat "$OUT/stderr")"
[ "$(cat "$OUT/stdout")" = "body line" ] || fail "bash must take the rest of the command as the body: $(cat "$OUT/stdout")"
bash -c 'cat > '"$OUT"'/f.md <<EOF
EOF' < /dev/null
[ -f "$OUT/f.md" ] && [ ! -s "$OUT/f.md" ] || fail "an empty heredoc must succeed and write an empty file"

echo "PASS: incomplete-heredocs"
