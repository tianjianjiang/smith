#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
HOOK="$HERE/../../../smith-ctx-claude/scripts/personal-data-guard.mjs"
WORK="$(scratch_folder)"

fail() { echo "FAIL: $1"; exit 1; }

FIXTURE_EMAIL="someone@example.invalid"
FIXTURE_PHONE="+81-90-0000-0000"
printf '[user]\n\temail = %s\n\tname = Fixture Person Name\n' "$FIXTURE_EMAIL" \
  > "$WORK/gitconfig"
: > "$WORK/gitconfig-empty"
printf '{"protectedIdentifiers":["%s"]}\n' "$FIXTURE_PHONE" > "$WORK/config.json"
printf 'not json' > "$WORK/config-malformed.json"
printf '{"protectedIdentifiers":["%s",819000000000]}\n' "$FIXTURE_PHONE" \
  > "$WORK/config-with-a-number.json"

GUARD_GITCONFIG="$WORK/gitconfig"
GUARD_CONFIG="$WORK/config.json"
run() {
  (
    cd "$WORK" || exit 99
    printf '%s' "$1" | HOME="/Users/fixture.person" \
      GIT_CONFIG_GLOBAL="$GUARD_GITCONFIG" GIT_CONFIG_NOSYSTEM=1 \
      SMITH_PERSONAL_DATA_GUARD_CONFIG="$GUARD_CONFIG" \
      node "$HOOK" 2>"$WORK/stderr" >"$WORK/stdout"
  )
}
blocks() {
  run "$2"
  code=$?
  [ "$code" = 2 ] || fail "$1: expected exit 2, got $code"
  grep -qF "Blocked:" "$WORK/stderr" || fail "$1: expected a refusal on stderr"
  grep -qiF -e "$FIXTURE_EMAIL" -e "$FIXTURE_PHONE" -e "Fixture Person Name" -e "fixture-login" "$WORK/stderr" \
    && fail "$1: the refusal printed a protected string"
  return 0
}
passes() {
  run "$2"
  code=$?
  [ "$code" = 0 ] || fail "$1: expected exit 0, got $code: $(cat "$WORK/stderr")"
  [ -s "$WORK/stdout" ] && fail "$1: expected silent, got: $(cat "$WORK/stdout")"
  return 0
}
advises() {
  run "$2"
  code=$?
  [ "$code" = 0 ] || fail "$1: expected exit 0, got $code: $(cat "$WORK/stderr")"
  grep -qF "$3" "$WORK/stdout" \
    || fail "$1: expected the advisory to say '$3', got: $(cat "$WORK/stdout")"
}

LS='{"tool_name":"Bash","tool_input":{"command":"ls"}}'

blocks "address from git in a request" \
  '{"tool_name":"Bash","tool_input":{"command":"curl https://example.invalid/?email=someone%40example.invalid"}}'
blocks "string from the config file" \
  '{"tool_name":"Write","tool_input":{"content":"call +81-90-0000-0000"}}'
blocks "name from git, spaces and all" \
  '{"tool_name":"Edit","tool_input":{"new_string":"author = Fixture Person Name"}}'
passes "call without personal data" "$LS"
passes "stdin that does not parse" 'not json at all'
passes "payload without a tool_input" '{"tool_name":"Bash"}'

GUARD_CONFIG="$WORK/config-malformed.json"
advises "config file that cannot be used" "$LS" "protectedIdentifiers"
blocks "git's strings still block beside an unusable config file" \
  '{"tool_name":"WebSearch","tool_input":{"query":"someone@example.invalid"}}'

GUARD_CONFIG="$WORK/config-with-a-number.json"
advises "config entry that is not a string" "$LS" "protectedIdentifiers"
blocks "the config file's strings still block beside one that is not" \
  '{"tool_name":"Write","tool_input":{"content":"call +81-90-0000-0000"}}'

GUARD_CONFIG="$WORK/missing.json"
passes "a missing config file is the ordinary case" "$LS"
GUARD_GITCONFIG="$WORK/gitconfig-empty"
advises "no protected string from either source" "$LS" "nothing is protected"

GUARD_CONFIG="$WORK/config-with-identity.json"
GUARD_GITCONFIG="$WORK/gitconfig-public"
PUBLIC_EMAIL="1234567+fixture-login@users.noreply.github.com"
SIGNATURE="Fixture Person Name <$PUBLIC_EMAIL>"
printf "[user]\n\temail = %s\n\temail = %s\n\tname = Earlier Fixture Name\n\tname = Fixture Person Name\n" "$FIXTURE_EMAIL" "$PUBLIC_EMAIL" > "$GUARD_GITCONFIG"
printf "{\"protectedIdentifiers\":[\"Fixture Person Name\",\"Longer Fixture Person Name\",\"fixture-login\",\"%s\",\"%s\"]}\n" "$PUBLIC_EMAIL" "$FIXTURE_EMAIL" > "$GUARD_CONFIG"
call() {
  node -e "
    const [tool, ...pairs] = process.argv.slice(1);
    const input = {};
    for (let i = 0; i < pairs.length; i += 2) input[pairs[i]] = pairs[i + 1];
    console.log(JSON.stringify({ tool_name: tool, tool_input: input }));
  " "$@"
}
write() { call Write file_path "$WORK/any/file.txt" content "$1"; }

passes "signature in the authors line of a decision record" \
  "$(write "$(printf -- "---\nauthors: [\"%s\"]\n---\n\nThe body.\n" "$SIGNATURE")")"
passes "signature in a sign-off line" "$(write "Signed-off-by: $SIGNATURE")"
passes "signature inside a sentence, twice" "$(write "Written by $SIGNATURE, reviewed by ($SIGNATURE).")"
passes "signature put in by an edit" \
  "$(call Edit file_path "$WORK/any/file.txt" old_string "authors: []" new_string "authors: [\"$SIGNATURE\"]")"

blocks "signature in a shell command" "$(call Bash command "echo '$SIGNATURE' > file.txt")"
blocks "signature in a URL" "$(call WebFetch url "https://example.invalid/?q=$SIGNATURE")"
blocks "signature in a subagent prompt" "$(call Agent prompt "Sign as $SIGNATURE.")"
blocks "signature in a search" "$(call Grep pattern "$SIGNATURE")"
blocks "signature in another writing tool" "$(call NotebookEdit notebook_path "a.ipynb" new_source "$SIGNATURE")"
blocks "signature in the content of a tool that writes no file" "$(call mcp__chat__send content "$SIGNATURE")"
blocks "signature in the new_string of a tool that writes no file" "$(call mcp__chat__send new_string "$SIGNATURE")"
blocks "signature in the path of the file" "$(call Write file_path "$WORK/$SIGNATURE.txt" content "The body.")"
blocks "signature in the old text of an edit" \
  "$(call Edit file_path "$WORK/any/file.txt" old_string "$SIGNATURE" new_string "$SIGNATURE")"
blocks "name alone" "$(write "Written by Fixture Person Name.")"
blocks "name alone beside a signature" "$(write "$SIGNATURE is Fixture Person Name.")"
blocks "public address alone" "$(write "Write to $PUBLIC_EMAIL.")"
blocks "name with another protected address" "$(write "Fixture Person Name <$FIXTURE_EMAIL>")"
blocks "another protected address beside a signature" "$(write "$SIGNATURE, $FIXTURE_EMAIL")"
blocks "longer protected name that ends in the name" "$(write "By Longer $SIGNATURE")"
blocks "signature directly after a letter" "$(write "X$SIGNATURE")"
blocks "signature directly after a letter outside ASCII" "$(write "由$SIGNATURE")"
blocks "signature directly after a digit" "$(write "7$SIGNATURE")"
blocks "longer address that starts with the public one" "$(write "Fixture Person Name <$PUBLIC_EMAIL.example.invalid>")"
blocks "longer address that ends in the public one" "$(write "Fixture Person Name <x$PUBLIC_EMAIL>")"
grep -qF "«git user.name» <«git user.email»>" "$WORK/stderr" || fail "the refusal does not name the public signature"
grep -qF "public signature is not personal data" "$WORK/stderr" || fail "the refusal does not say what the public signature is"
grep -qF "may stand in the text that a file-write tool writes to a file, not directly after a letter or a digit." "$WORK/stderr" || fail "the refusal does not say where the public signature may stand"

GUARD_GITCONFIG="$WORK/gitconfig-longer-address"
printf "[user]\n\temail = %s.example.invalid\n\tname = Fixture Person Name\n" "$PUBLIC_EMAIL" > "$GUARD_GITCONFIG"
blocks "git address that only holds the no-reply ending" "$(write "Fixture Person Name <$PUBLIC_EMAIL.example.invalid>")"

GUARD_GITCONFIG="$WORK/gitconfig"
blocks "name and address when git holds a real address" "$(write "Fixture Person Name <$FIXTURE_EMAIL>")"
blocks "signature of an identity that is not in force" "$(write "$SIGNATURE")"

git init -q "$WORK/session"
git -C "$WORK/session" config user.email "$PUBLIC_EMAIL"
git -C "$WORK/session" config user.name "Fixture Person Name"
passes "signature that is in force in the session's folder" \
  "{\"cwd\":\"$WORK/session\",\"tool_name\":\"Write\",\"tool_input\":{\"content\":\"$SIGNATURE\"}}"

echo "PASS: personal-data-guard"
