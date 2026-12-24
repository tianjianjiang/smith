#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
GUARD="$HERE/../../../smith-ctx-claude/scripts/external-write-guard.mjs"
RECORD="$HERE/../../../smith-ctx-claude/scripts/external-write-approval.mjs"
. "$HERE/../../../tools/test/helpers/json-string.sh"

WORK=$(scratch_folder)
TMPDIR="$WORK/tmp"
mkdir "$TMPDIR"
export TMPDIR

fail() { echo "FAIL: $1"; exit 1; }
BODY="Weekly summary: the migration finished on Tuesday."
CALL_TEXT="gh pr comment 7 --body \"$BODY\""

guard_input() {
  printf '{"tool_name":"Bash","cwd":"%s","session_id":"%s","permission_mode":"%s","tool_input":{"command":%s}}' \
    "$WORK" "$2" "$3" "$(json_string "$1")"
}
decision_of() { printf '%s' "$1" | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{console.log(JSON.parse(s).hookSpecificOutput.permissionDecision)}catch{console.log("none")}})'; }
guard() { guard_input "$@" | node "$GUARD"; }
is_decision() {
  got=$(decision_of "$(guard "$2" "${4:-s1}" "${5:-bypassPermissions}")")
  [ "$got" = "$3" ] || fail "$1: expected $3, got $got"
}
# The question text an agent copies from the deny reason.
dictated_question() {
  guard "$1" "${2:-s1}" bypassPermissions | node -e '
    let s = "";
    process.stdin.on("data", (d) => (s += d)).on("end", () => {
      const reason = JSON.parse(s).hookSpecificOutput.permissionDecisionReason;
      const lines = reason.split("\n");
      const from = lines.indexOf("----- question text -----");
      const to = lines.indexOf("----- end of question text -----");
      process.stdout.write(lines.slice(from + 1, to).join("\n"));
    });'
}
post_input() { # question answer session approve-description
  node -e '
    const [question, answer, session, description] = process.argv.slice(1);
    let given = answer;
    if (answer.startsWith("[")) given = JSON.parse(answer);
    process.stdout.write(JSON.stringify({
      hook_event_name: "PostToolUse",
      tool_name: "AskUserQuestion",
      session_id: session,
      tool_input: { questions: [{ question, header: "Write", multiSelect: false, options: [{ label: "Approve once", description }, { label: "Do not run", description: "Leave it unwritten" }] }] },
      tool_response: { questions: [], answers: { [question]: given } },
    }));' "$1" "$2" "${3:-s1}" ${4+"$4"}
}
answer() { post_input "$1" "$2" "${3:-s1}" ${4+"$4"} | node "$RECORD" || fail "the PostToolUse hook crashed"; }

QUESTION=$(dictated_question "$CALL_TEXT")
case "$QUESTION" in *"Call: "*) ;; *) fail "the dictated question holds no Call line: $QUESTION" ;; esac

# §bypass-deny before any approval
is_decision "no approval: denied" "$CALL_TEXT" deny

# §approval-label-only: only the dictated label approves
answer "$QUESTION" "Yes"
is_decision "the keyword Yes is not an approval" "$CALL_TEXT" deny
answer "$QUESTION" "yes"
is_decision "the keyword yes is not an approval" "$CALL_TEXT" deny
answer "$QUESTION" "Go ahead"
is_decision "the agent's own label is not an approval" "$CALL_TEXT" deny
answer "$QUESTION" "approve once"
is_decision "a label in another letter case is not an approval" "$CALL_TEXT" deny
answer "$QUESTION" "Do not run"
is_decision "the decline label is not an approval" "$CALL_TEXT" deny
answer "$QUESTION" '["Approve once","Do not run"]'
is_decision "two labels selected is not an approval" "$CALL_TEXT" deny
answer "does the plan look right?" "Approve once"
is_decision "a question with no Call line is not an approval" "$CALL_TEXT" deny
answer "$QUESTION
$QUESTION" "Approve once"
is_decision "a question with two Call lines is not an approval" "$CALL_TEXT" deny
answer "Call: not json" "Approve once"
is_decision "a malformed Call line is not an approval" "$CALL_TEXT" deny
answer "Call: {\"cwd\":\"/\"}" "Approve once"
is_decision "a Call line of the wrong shape is not an approval" "$CALL_TEXT" deny
got=$(printf 'not json' | node "$RECORD" 2>&1)
[ "$?" = 1 ] && [ "$got" = "hook input unreadable: SyntaxError after reading 8 characters" ] || fail "garbage input must exit 1 with only the unreadable-input note, got: $got"
printf '{"tool_name":"Bash","session_id":"s1","tool_input":{}}' | node "$RECORD" || fail "another tool crashed the PostToolUse hook"
is_decision "garbage and other tools record nothing" "$CALL_TEXT" deny

# a question that quotes another call approves that call, not this one
OTHER_QUESTION=$(dictated_question "gh pr comment 8 --body \"$BODY\"")
answer "$OTHER_QUESTION" "Approve once"
is_decision "an approval for another call does not match" "$CALL_TEXT" deny

# §approval-record and §approval-once
answer "$QUESTION" "Approve once"
is_decision "a different body does not match"     "gh pr comment 7 --body \"$BODY.\"" deny
is_decision "another session does not match"      "$CALL_TEXT" deny s2
is_decision "the approved call proceeds once"     "$CALL_TEXT" allow
is_decision "the next identical call is denied"   "$CALL_TEXT" deny
used=$(ls "$TMPDIR/smith-external-write-approvals/s1" | grep -c '\.used$')
[ "$used" = 1 ] || fail "the consumed approval was not renamed to .used (found $used)"
unused=$(ls "$TMPDIR/smith-external-write-approvals/s1" | grep -c '\.ok$')
[ "$unused" = 1 ] || fail "the approval of the other call must remain (found $unused)"

# the selected label as an array of one, and the same call twice approved twice
answer "$QUESTION" '["Approve once"]'
answer "$QUESTION" "Approve once"
is_decision "first of two approvals"   "$CALL_TEXT" allow
is_decision "second of two approvals"  "$CALL_TEXT" allow
is_decision "no third call"            "$CALL_TEXT" deny

# the host may return the selected label followed by that option's description
DESCRIPTION="Run this exact call once"
answer "$QUESTION" "Approve once — 但先改標題" s1 "$DESCRIPTION"
is_decision "other text after the label is not an approval" "$CALL_TEXT" deny
answer "$QUESTION" "Approve once — $DESCRIPTION, after a new title" s1 "$DESCRIPTION"
is_decision "text after the description is not an approval" "$CALL_TEXT" deny
answer "$QUESTION" "Approve once — Leave it unwritten" s1 "$DESCRIPTION"
is_decision "another option's description is not an approval" "$CALL_TEXT" deny
answer "$QUESTION" "Approve once — " s1 ""
is_decision "a separator with an empty description is not an approval" "$CALL_TEXT" deny
two_approve_options() {
  post_input "$QUESTION" "$1" s1 "$DESCRIPTION" |
    sed 's/{"label":"Do not run"/{"label":"Approve once"/' |
    node "$RECORD" || fail "the PostToolUse hook crashed"
}
two_approve_options "Approve once"
is_decision "two options with the approving label approve nothing" "$CALL_TEXT" deny
two_approve_options "Approve once — $DESCRIPTION"
is_decision "nor with one of their descriptions" "$CALL_TEXT" deny
answer "$QUESTION" "Approve once — $DESCRIPTION" s1 "$DESCRIPTION"
is_decision "the label with its own description approves" "$CALL_TEXT" allow

# one approval is one approval: an approved call is not asked again in a mode that asks
answer "$QUESTION" "Approve once"
is_decision "an approved call skips the dialog in default mode" "$CALL_TEXT" allow s1 default
is_decision "and is asked again afterwards"                     "$CALL_TEXT" ask s1 default

# a session id with unsafe characters stays inside the store
answer "$QUESTION" "Approve once" "../../escape"
is_decision "an unsafe session id still matches itself" "$CALL_TEXT" allow "../../escape" bypassPermissions
[ ! -e "$WORK/escape" ] && [ ! -e "$TMPDIR/escape" ] || fail "an unsafe session id escaped the store"

# dontAsk denies AskUserQuestion itself, so nothing approves a write there
answer "$QUESTION" "Approve once"
is_decision "dontAsk denies even when an approval exists" "$CALL_TEXT" deny s1 dontAsk
is_decision "and the approval still serves the mode that can ask" "$CALL_TEXT" allow s1 bypassPermissions

# the approval binds to the resolved payload: a body file that changes needs a new question
printf 'First version of the body.\n' > "$WORK/body.md"
FILE_CALL="gh pr comment 7 --body-file body.md"
FILE_QUESTION=$(dictated_question "$FILE_CALL")
case "$FILE_QUESTION" in *"First version of the body."*) ;; *) fail "the question must show the file text: $FILE_QUESTION" ;; esac
answer "$FILE_QUESTION" "Approve once"
printf 'Second version of the body.\n' > "$WORK/body.md"
is_decision "a changed body file is denied after approval" "$FILE_CALL" deny
printf 'First version of the body.\n' > "$WORK/body.md"
is_decision "the unchanged body file proceeds once" "$FILE_CALL" allow
is_decision "and not twice" "$FILE_CALL" deny

# an MCP write follows the same flow
PAGE="12345678-90ab-cdef-1234-567890abcdef"
mcp_input() {
  printf '{"tool_name":"mcp__plugin_Notion_notion__notion-update-page","cwd":"%s","session_id":"s1","permission_mode":"bypassPermissions","tool_input":{"page_id":"%s","command":"replace_content","new_str":%s}}' \
    "$WORK" "$PAGE" "$(json_string "$BODY")"
}
MCP_QUESTION=$(mcp_input | node "$GUARD" | node -e '
  let s = "";
  process.stdin.on("data", (d) => (s += d)).on("end", () => {
    const lines = JSON.parse(s).hookSpecificOutput.permissionDecisionReason.split("\n");
    process.stdout.write(lines.slice(lines.indexOf("----- question text -----") + 1, lines.indexOf("----- end of question text -----")).join("\n"));
  });')
[ "$(decision_of "$(mcp_input | node "$GUARD")")" = deny ] || fail "an MCP write without approval must be denied"
answer "$MCP_QUESTION" "Approve once"
[ "$(decision_of "$(mcp_input | node "$GUARD")")" = allow ] || fail "an approved MCP write must proceed"
[ "$(decision_of "$(mcp_input | node "$GUARD")")" = deny ] || fail "an MCP approval must be used once"

echo "PASS: external-write-approval"
