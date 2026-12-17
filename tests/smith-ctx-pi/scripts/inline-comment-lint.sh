#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
EXTENSION="$ROOT/smith-ctx-pi/scripts/inline-comment-lint.mjs"
CORE="$ROOT/smith-standards/scripts/lib/inline-comments.mjs"
. "$ROOT/tools/test/helpers/pi-extension.sh"
. "$ROOT/tools/test/helpers/pi-loader.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/inline-comment-lint.mjs does not exist"

# §append: the advisory is added to the result of a write or an edit that adds a comment block, which stays as it was
out=$(pi_tool_result "$EXTENSION" write '{"path":"/x/a.js","content":"// note\nconst a = 1;\n/* b */\nlet c;"}') || fail "crashed on a write"
[ "$(pi_field "$out" '.result.content.length')" = 2 ] || fail "the result must hold its text and the advisory: $out"
[ "$(pi_field "$out" '.result.content[0].text')" = done ] || fail "the original text must stay first: $out"
pi_expect "the advisory counts the blocks" "inline-comment-lint: this edit adds 2 comment block(s). @smith-standards (Inline Comments section): NEVER add inline comments to code." "$(pi_field "$out" '.result.content[1].text')"
pi_expect "it names the exception" "Allowed exceptions: config file value documentation (.env)." "$(pi_field "$out" '.result.content[1].text')"
[ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "an advisory opens no dialog: $out"

# an edit: the text is the new text of every edit, and the file kind comes from the path
out=$(pi_tool_result "$EXTENSION" edit '{"path":"/x/a.py","edits":[{"oldText":"a","newText":"# why\nx = 1\n"},{"oldText":"b","newText":"y = 2"}]}') || fail "crashed on an edit"
pi_expect "an edit that adds a comment" "this edit adds 1 comment block(s)." "$(pi_field "$out" '.result.content[1].text')"
out=$(pi_tool_result "$EXTENSION" edit '{"path":"/x/a.py","edits":[{"oldText":"a","newText":"# one\nx = 1"},{"oldText":"b","newText":"# two\ny = 2"}]}') || fail "crashed on two edits"
pi_expect "two edits give two blocks" "this edit adds 2 comment block(s)." "$(pi_field "$out" '.result.content[1].text')"

# §spared
for case in \
  'write|{"path":"/x/a.js","content":"const a = 1;\n"}' \
  'write|{"path":"/x/a.md","content":"// not code\n"}' \
  'write|{"path":"/x/a.sh","content":"#!/bin/sh\necho 1\n"}' \
  'write|{"path":"/x/a.txt","content":"# text"}' \
  'edit|{"path":"/x/a.js","edits":[]}' \
  'write|{"path":"/x/a.js"}' \
  'read|{"path":"/x/a.js"}' \
  'bash|{"command":"// x"}'; do
  tool=${case%%|*}; input=${case#*|}
  out=$(pi_tool_result "$EXTENSION" "$tool" "$input") || fail "crashed on $case"
  [ "$(pi_field "$out" .result)" = null ] || fail "no advisory for $case: $out"
done

# §failure
pi_check_advisory_failure "$EXTENSION" inline-comment-lint write

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_(CONFIG|PROJECT)' "$EXTENSION" "$CORE" > /dev/null; then fail "the extension or the core names Claude Code"; fi

pi_loads "$EXTENSION" tool_result; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: pi inline-comment-lint$loaded"
