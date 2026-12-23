#!/bin/sh
# Two sections, each in its own subshell: the script with the session model
# stamped by the Claude Code hook, then the script and its checking library
# with fake model sources.
(
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
. "$HERE/../../../tools/test/helpers/skill-links.sh"
CMD="$HERE/../../../smith-style/scripts/attribution.sh"
STAMP="$HERE/../../../smith-ctx-claude/scripts/attribution-model-stamp.sh"

fail() { echo "FAIL: $1"; exit 1; }

command -v jq >/dev/null 2>&1 || { echo "SKIP: attribution (jq not installed)"; exit 0; }

TMP=$(scratch_folder) || fail "mktemp"
CLAUDE_CONFIG_DIR="$TMP/config"
export CLAUDE_CONFIG_DIR
unset CLAUDE_CODE_SESSION_ID
unset PI_MODEL
mkdir -p "$CLAUDE_CONFIG_DIR/plans"
WORK="$TMP/work"
mkdir -p "$WORK"

stamp() { printf '{"session_id":"s1","cwd":"%s","transcript_path":"%s"}' "$WORK" "$1" | "$STAMP"; }
run()   { ( cd "$WORK" && CLAUDE_CODE_SESSION_ID=s1 "$CMD" "$@" ); }

TR="$TMP/t.jsonl"
printf '%s\n' '{"type":"user","message":{"role":"user"}}' > "$TR"
printf '%s\n' '{"type":"assistant","message":{"model":"claude-opus-4-8"}}' >> "$TR"

out=$(run 2>/dev/null); rc=$?
[ "$rc" = 1 ] || fail "no model file: expected exit 1, got $rc"
[ -z "$out" ] || fail "no model file: expected no output, got: $out"

# pi tells its model through the environment of the shell it runs: the pi source gives Pi:«id»
out=$(PI_MODEL=model-x run value); rc=$?
[ "$rc" = 0 ] && [ "$out" = "Pi:model-x" ] || fail "pi model source: expected Pi:model-x, got exit $rc and: $out"
out=$(PI_MODEL="not a model" run value 2>/dev/null); rc=$?
[ "$rc" = 1 ] || fail "a pi model id that breaks the value format must give no value, got exit $rc and: $out"

# a skill folder may be reached through a link: the sources are found from the script's physical folder
make_skill_links "$TMP/linked" "$HERE/../../.." smith-style smith-ctx-claude smith-ctx-pi || fail "could not link the skill folders"
out=$(cd "$WORK" && PI_MODEL=model-x "$TMP/linked/skills/style/scripts/attribution.sh" value); rc=$?
[ "$rc" = 0 ] && [ "$out" = "Pi:model-x" ] || fail "through a link: expected Pi:model-x, got exit $rc and: $out"

stamp "$TR" || fail "stamper crashed"

# the Claude Code source comes first: a stamped session keeps its Claude value even with PI_MODEL set
out=$(PI_MODEL=model-x run value)
[ "$out" = "Claude:claude-opus-4-8" ] || fail "a stamped Claude model must win over PI_MODEL, got: $out"

out=$(run); rc=$?
[ "$rc" = 0 ] || fail "full line: expected exit 0, got $rc"
[ "$out" = "Assisted-by: Claude:claude-opus-4-8" ] || fail "full line: got: $out"

out=$(run value)
[ "$out" = "Claude:claude-opus-4-8" ] || fail "value mode: got: $out"

EMPTY="$TMP/empty.jsonl"
printf '%s\n' '{"type":"user"}' > "$EMPTY"
stamp "$EMPTY" || fail "empty-transcript stamp crashed"
out=$(run)
[ "$out" = "Assisted-by: Claude:claude-opus-4-8" ] || fail "empty transcript must not clobber: got: $out"

SWITCH="$TMP/switch.jsonl"
printf '%s\n' '{"type":"assistant","message":{"model":"claude-sonnet-5"}}' > "$SWITCH"
stamp "$SWITCH" || fail "switch stamp crashed"
out=$(run)
[ "$out" = "Assisted-by: Claude:claude-sonnet-5" ] || fail "model switch not tracked: got: $out"

SENT="$TMP/sentinel.jsonl"
printf '%s\n' '{"type":"assistant","message":{"model":"<synthetic>"}}' > "$SENT"
stamp "$SENT" || fail "sentinel stamp crashed"
out=$(run)
[ "$out" = "Assisted-by: Claude:claude-sonnet-5" ] || fail "sentinel <synthetic> must not clobber: got: $out"

USERLINE="$TMP/userline.jsonl"
printf '%s\n' '{"type":"assistant","message":{"model":"claude-opus-4-8"}}' > "$USERLINE"
printf '%s\n' '{"type":"user","message":{"role":"user","content":"the word assistant here"}}' >> "$USERLINE"
stamp "$USERLINE" || fail "userline stamp crashed"
out=$(run)
[ "$out" = "Assisted-by: Claude:claude-opus-4-8" ] || fail "user line quoting assistant must be skipped: got: $out"

SIDE="$TMP/side.jsonl"
printf '%s\n' '{"type":"assistant","message":{"model":"claude-opus-4-8"}}' > "$SIDE"
printf '%s\n' '{"type":"assistant","isSidechain":true,"message":{"model":"claude-haiku-4-5"}}' >> "$SIDE"
stamp "$SIDE" || fail "sidechain stamp crashed"
out=$(run)
[ "$out" = "Assisted-by: Claude:claude-opus-4-8" ] || fail "sidechain model must be excluded: got: $out"

MF=$(ls "$CLAUDE_CONFIG_DIR/plans/".assisted-model-* 2>/dev/null | head -1)
[ -n "$MF" ] || fail "model file not found for direct-write cases"

printf '%s\n' '<synthetic>' > "$MF"
out=$(run 2>/dev/null); rc=$?
[ "$rc" = 1 ] || fail "garbage model file: expected exit 1, got $rc"
[ -z "$out" ] || fail "garbage model file: expected no output, got: $out"

printf '   \n' > "$MF"
out=$(run 2>/dev/null); rc=$?
[ "$rc" = 1 ] || fail "whitespace-only model file: expected exit 1, got $rc"
[ -z "$out" ] || fail "whitespace-only: expected no output, got: $out"

printf 'claude-opus-4-8\r\n' > "$MF"
out=$(run)
[ "$out" = "Assisted-by: Claude:claude-opus-4-8" ] || fail "CRLF not stripped: got: $out"

BEDROCK="$TMP/bedrock.jsonl"
printf '%s\n' '{"type":"assistant","message":{"model":"us.anthropic.claude-opus-4-8"}}' > "$BEDROCK"
stamp "$BEDROCK" || fail "bedrock stamp crashed"
out=$(run)
[ "$out" = "Assisted-by: Claude:us.anthropic.claude-opus-4-8" ] || fail "provider-prefixed id: got: $out"

out=$(cd "$TMP" && CLAUDE_CODE_SESSION_ID=s1 "$CMD")
[ "$out" = "Assisted-by: Claude:us.anthropic.claude-opus-4-8" ] || fail "the session key must not depend on the directory: got: $out"
out=$(cd "$WORK" && CLAUDE_CODE_SESSION_ID=s2 "$CMD" 2>/dev/null); rc=$?
[ "$rc" = 1 ] || fail "another session must not read this session's model: got exit $rc"
out=$(cd "$WORK" && "$CMD" 2>/dev/null); rc=$?
[ "$rc" = 1 ] || fail "no session id must give no model: got exit $rc"
printf '{"session_id":"../escape","transcript_path":"%s"}' "$TR" | "$STAMP" || fail "unsafe session id stamp crashed"
[ ! -e "$CLAUDE_CONFIG_DIR/escape" ] || fail "an unsafe session id must not choose the file path"

printf 'not json at all' | "$STAMP" || fail "malformed stdin must not crash stamper"

LIB="$HERE/../../../smith-ctx-claude/scripts/attribution-lib.sh"
in_lib() { bash -c '. "$1"; shift; "$@"' _ "$LIB" "$@"; }

for id in claude-opus-5-5 claude-sonnet-4-5-20250929 us.anthropic.claude-opus-4-8 \
  us.anthropic.claude-opus-4-1-20250805-v1:0 claude-opus-4-1@20250805 claude-3-5-sonnet-20241022; do
  in_lib attribution_model_is_well_formed "$id" || fail "well-formed id rejected: $id"
done
for id in claude-- xclaude-. claude-: claude-@@ ...claude-... "<synthetic>" "claude-opus-4-8[1m]" "claude opus" ""; do
  in_lib attribution_model_is_well_formed "$id" && fail "malformed id accepted: $id"
done
XWORK="x1"
in_lib attribution_session_model "$XWORK" >/dev/null && fail "no model file must give no session model"
bash -c '. "$1"; printf "claude-opus-4-8\n" > "$(attribution_model_file "$2")"' _ "$LIB" "$XWORK" || fail "seed model file"
out=$(in_lib attribution_session_model "$XWORK")
[ "$out" = "claude-opus-4-8" ] || fail "session model from the model file: got: $out"
before=$(run)
for id in "claude-opus-4-8[1m]" "anthropic/claude-sonnet-4-5"; do
  printf '{"type":"assistant","message":{"model":"%s"}}\n' "$id" > "$TMP/malformed.jsonl"
  stamp "$TMP/malformed.jsonl" || fail "malformed-id stamp crashed"
  out=$(run)
  [ "$out" = "$before" ] || fail "malformed id $id must not be stamped: got: $out"
done
) || exit 1

(
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
SCRIPTS="$HERE/../../../smith-style/scripts"

fail() { echo "FAIL: $1"; exit 1; }

TMP=$(scratch_folder) || fail "mktemp"
ROOT="$TMP/smith"
mkdir -p "$ROOT/smith-style/scripts/lib" "$ROOT/agents"
cp "$SCRIPTS/attribution.sh" "$ROOT/smith-style/scripts/attribution.sh"
cp "$SCRIPTS/lib/attribution.mjs" "$ROOT/smith-style/scripts/lib/attribution.mjs"
SOURCES="$ROOT/smith-style/scripts/attribution-model-sources.txt"
CMD="$ROOT/smith-style/scripts/attribution.sh"

printf '#!/bin/sh\nexit 1\n' > "$ROOT/agents/silent.sh"
printf '#!/bin/sh\necho "Other:model-$1"\n' > "$ROOT/agents/other.sh"
printf '#!/bin/sh\necho "not a value"\n' > "$ROOT/agents/broken.sh"
chmod +x "$ROOT/agents/"*.sh

printf 'agents/silent.sh\n' > "$SOURCES"
out=$("$CMD" 2>/dev/null); rc=$?
[ "$rc" = 1 ] || fail "no source knows the model: expected exit 1, got $rc"
[ -z "$out" ] || fail "no source knows the model: expected no output, got: $out"

printf 'agents/silent.sh\nagents/broken.sh\n\nagents/other.sh' > "$SOURCES"
out=$("$CMD" s7)
[ "$out" = "Assisted-by: Other:model-s7" ] || fail "first source with a well-formed value wins, arguments pass through: got: $out"
out=$("$CMD" value s7)
[ "$out" = "Other:model-s7" ] || fail "value mode: got: $out"
out=$("$CMD" line s7)
[ "$out" = "Assisted-by: Other:model-s7" ] || fail "line mode: got: $out"

# --only names the one source to ask: it must be a line of the list, and nothing else runs
out=$("$CMD" value --only agents/other.sh s8)
[ "$out" = "Other:model-s8" ] || fail "--only asks the named source, arguments pass through: got: $out"
out=$("$CMD" line --only agents/other.sh s8)
[ "$out" = "Assisted-by: Other:model-s8" ] || fail "--only in line mode: got: $out"
out=$("$CMD" value --only agents/silent.sh 2>/dev/null); rc=$?
[ "$rc" = 1 ] && [ -z "$out" ] || fail "--only a source that knows nothing: expected exit 1 and no output, got $rc and: $out"
printf '#!/bin/sh\ntouch "%s"\necho "Ran:model"\n' "$TMP/ran" > "$ROOT/agents/outside.sh"
chmod +x "$ROOT/agents/outside.sh"
for path in agents/outside.sh "$ROOT/agents/other.sh" ../agents/other.sh "agents/other.sh " ""; do
  out=$("$CMD" value --only "$path" 2>"$TMP/err"); rc=$?
  [ "$rc" = 2 ] && [ -z "$out" ] || fail "--only a path that is no line of the list ($path): expected exit 2 and no value, got $rc and: $out"
  [ "$(wc -l < "$TMP/err" | tr -d " ")" = 1 ] || fail "--only a path that is no line of the list ($path): expected one line on standard error, got: $(cat "$TMP/err")"
done
[ ! -e "$TMP/ran" ] || fail "--only ran a script that is not a line of the list"
out=$("$CMD" value --only 2>/dev/null); rc=$?
[ "$rc" = 2 ] && [ -z "$out" ] || fail "--only without a path: expected exit 2 and no value, got $rc and: $out"

command -v node >/dev/null 2>&1 || { echo "SKIP: attribution core check (node not installed)"; exit 0; }

check() {
  node --input-type=module -e '
    const { expectedAttribution, attributionProblems } = await import(process.argv[1]);
    const attribution = expectedAttribution(...process.argv[3].split(" ").filter(Boolean));
    console.log(JSON.stringify(attributionProblems(process.argv[2], attribution)));
  ' "$ROOT/smith-style/scripts/lib/attribution.mjs" "$1" "${2:-s7}"
}

nl='
'
out=$(check "Body${nl}${nl}Assisted-by: Other:model-s7")
[ "$out" = "[]" ] || fail "the script's line passes: got: $out"
out=$(check "Body${nl}${nl}Assisted-by: Other:model-s7 [semgrep]")
[ "$out" = "[]" ] || fail "a tool suffix passes: got: $out"
out=$(check "Body only")
[ "$out" = '["no Assisted-by line"]' ] || fail "a missing line is not used: got: $out"
out=$(check "Body${nl}${nl}Assisted-by: Other:model-s8")
case "$out" in *"invalid line 'Assisted-by: Other:model-s8'"*) ;; *) fail "a different line is not used: got: $out" ;; esac
out=$(check "Body${nl}${nl}Assisted-by: Other:model-s7${nl}Assisted-by: Other:model-s9")
case "$out" in *"invalid line 'Assisted-by: Other:model-s9'"*) ;; *) fail "an extra line is not used: got: $out" ;; esac
out=$(check "Body${nl}${nl}Assisted-by: Other:model-s7${nl}assisted‐by: Other:x")
case "$out" in *"invalid line"*) ;; *) fail "a look-alike line is not used: got: $out" ;; esac
out=$(check "Body${nl}\`\`\`${nl}Assisted-by: Other:quoted${nl}\`\`\`${nl}Assisted-by: Other:model-s7")
[ "$out" = "[]" ] || fail "a line inside a closed fence is quoted text: got: $out"
out=$(check "Body${nl}\`\`\`${nl}Assisted-by: Other:wrong${nl}Assisted-by: Other:model-s7")
case "$out" in *"invalid line 'Assisted-by: Other:wrong'"*) ;; *) fail "an unclosed fence hides nothing: got: $out" ;; esac
zero_width_space=$(printf '\342\200\213')
out=$(check "Body${nl}Assisted${zero_width_space}-by: Other:wrong${nl}Assisted-by: Other:model-s7")
case "$out" in *"invalid line"*) ;; *) fail "a zero-width character does not hide a line: got: $out" ;; esac
out=$(check "Body on behalf of someone${nl}${nl}Assisted-by: Other:model-s7")
[ "$out" = "[\"the forbidden phrase 'on behalf of'\"]" ] || fail "on behalf of is forbidden: got: $out"
printf 'agents/silent.sh\n' > "$SOURCES"
out=$(check "Body${nl}${nl}Assisted-by: Other:model-s7")
[ "$out" = '["the session model is unknown"]' ] || fail "an unknown model blocks: got: $out"
) || exit 1

echo "PASS: attribution"
