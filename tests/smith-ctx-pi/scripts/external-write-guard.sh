#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
EXTENSION="$HERE/../../../smith-ctx-pi/scripts/external-write-guard.mjs"

fail() { echo "FAIL: $1"; exit 1; }

# Runs the extension against a fake pi. $1: JSON of the tool_call event,
# $2: JSON of the context fields, $3: how confirm answers (true, false, throw).
run() {
  ORCA_TERMINAL_HANDLE= node --input-type=module -e "
    import register from '$EXTENSION';
    const handlers = {};
    register({ on: (name, handler) => { handlers[name] = handler; } });
    const [event, fields, answer] = process.argv.slice(1);
    const shown = [];
    const ctx = {
      cwd: '/',
      ...JSON.parse(fields),
      ui: {
        confirm: async (title, message) => {
          shown.push({ title, message });
          if (answer === 'throw') throw new Error('dialog failed');
          return answer === 'true';
        },
      },
    };
    const result = await handlers.tool_call(JSON.parse(event), ctx);
    console.log(JSON.stringify({ result: result ?? null, shown }));
  " "$1" "$2" "$3"
}
field() { # json field-path
  node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{const v=eval("("+s+")"+process.argv[1]);console.log(typeof v==="string"?v:JSON.stringify(v))})' "$2" <<EOF
$1
EOF
}
expect() { # name expected-substring actual
  printf '%s' "$3" | grep -q -F -e "$2" || fail "$1: expected '$2' in: $3"
}

BODY="Weekly summary: the migration finished on Tuesday."
GH_WRITE=$(node -e 'console.log(JSON.stringify({ toolName: "bash", input: { command: `gh pr comment 7 --body "${process.argv[1]}"` } }))' "$BODY")
UI='{"hasUI":true}'
NO_UI='{"hasUI":false}'

# the dialog shows the payload and its answer decides
out=$(run "$GH_WRITE" "$UI" true) || fail "the extension crashed on a confirmed write"
[ "$(field "$out" .result)" = null ] || fail "a confirmed write must run: $out"
expect "the dialog shows the text" "Text: $BODY" "$(field "$out" '.shown[0].message')"
expect "the dialog shows the target" "Target: '7'" "$(field "$out" '.shown[0].message')"
expect "the dialog shows the exact call" "Call: {" "$(field "$out" '.shown[0].message')"
[ "$(field "$out" '.shown.length')" = 1 ] || fail "one dialog per write: $out"

out=$(run "$GH_WRITE" "$UI" false) || fail "the extension crashed on a cancelled write"
expect "a cancelled write is blocked" '"block":true' "$out"
expect "the reason names the user's refusal" "the user did not approve it" "$out"

# no dialog, no write
out=$(run "$GH_WRITE" "$NO_UI" true) || fail "the extension crashed without a UI"
expect "without a UI the write is blocked" '"block":true' "$out"
expect "and no dialog was tried" '"shown":[]' "$out"

# a failing dialog blocks
out=$(run "$GH_WRITE" "$UI" throw) || fail "the extension crashed when the dialog failed"
expect "a failing dialog blocks" '"block":true' "$out"

# reads and other tools pass without a dialog
for event in \
  '{"toolName":"bash","input":{"command":"gh pr view 7"}}' \
  '{"toolName":"bash","input":{"command":"ls -la"}}' \
  '{"toolName":"read","input":{"path":"/x"}}' \
  '{"toolName":"mcp__plugin_Notion_notion__notion-fetch","input":{"id":"a"}}'; do
  out=$(run "$event" "$UI" false) || fail "the extension crashed on $event"
  expect "no block for $event" '"result":null' "$out"
  expect "no dialog for $event" '"shown":[]' "$out"
done

# an MCP write the core lists goes through the dialog
MCP='{"toolName":"mcp__plugin_Notion_notion__notion-update-page","input":{"page_id":"12345678-90ab-cdef-1234-567890abcdef","command":"replace_content","new_str":"hello team"}}'
out=$(run "$MCP" "$UI" true) || fail "the extension crashed on an MCP write"
expect "an MCP write shows its text" "Text: hello team" "$(field "$out" '.shown[0].message')"

# pi names MCP tools after the user's server names; a write gets a dialog, a read does not
SLACK_SEND='{"toolName":"mcp__slack__slack_send_message","input":{"channel_id":"C0ABC12345","message":"hi"}}'
out=$(run "$SLACK_SEND" "$UI" true) || fail "the extension crashed on a pi-style Slack send"
[ "$(field "$out" '.shown.length')" = 1 ] || fail "a pi-style Slack send must go through the dialog: $out"
out=$(run '{"toolName":"mcp__notion__notion-update-page","input":{"page_id":"12345678-90ab-cdef-1234-567890abcdef","command":"replace_content","new_str":"hello team"}}' "$UI" true) || fail "the extension crashed on a pi-style Notion update"
expect "a pi-style Notion update shows its text" "Text: hello team" "$(field "$out" '.shown[0].message')"
for event in '{"toolName":"mcp__slack__slack_read_canvas","input":{}}' '{"toolName":"mcp__slack__slack_send_message_draft","input":{}}'; do
  out=$(run "$event" "$UI" false) || fail "the extension crashed on $event"
  expect "no dialog for $event" '"shown":[]' "$out"
done

# a write behind a wrapper and one the core cannot read fully are shown too
out=$(run '{"toolName":"bash","input":{"command":"timeout 5 gh pr comment 9 --body \"Never shown text\""}}' "$UI" true) || fail "the extension crashed on a wrapped write"
expect "a wrapped write is shown" "Text: Never shown text" "$(field "$out" '.shown[0].message')"
out=$(run '{"toolName":"bash","input":{"command":"echo \"gh pr comment 1 --body hi\" | sh"}}' "$UI" true) || fail "the extension crashed on a stdin shell"
expect "a hidden write says it was not fully checked" "Not fully checked" "$(field "$out" '.shown[0].message')"

bash_event() { node -e 'console.log(JSON.stringify({ toolName: "bash", input: { command: process.argv[1] } }))' "$1"; }
Q="'"
READ_ONLY="cd /x && git status -sb | head -5 && git fetch -q && git log --oneline -1 origin/main && git ls-files | grep -E ${Q}(^|/)(intent|spec|plan|design)\\\\.md\$${Q} | grep -v ${Q}^docs/${Q}; echo ---; git ls-files docs | grep -E ${Q}smith-(checkpoint|ctx-claude|gh-pr|review)/${Q} | head -80"
for command in "$READ_ONLY" "grep ${Q}md\$${Q} f && gh pr view 1" "echo gh-pr | sh"; do
  out=$(run "$(bash_event "$command")" "$UI" false) || fail "the extension crashed on: $command"
  expect "no dialog for: $command" '"shown":[]' "$out"
done
for command in "gh pr comment 1 --body \$${Q}x\\ny${Q}" "gh pr \$${Q}comment${Q} 1 --body hi"; do
  out=$(run "$(bash_event "$command")" "$UI" true) || fail "the extension crashed on: $command"
  [ "$(field "$out" '.shown.length')" = 1 ] || fail "a real ANSI-C string keeps the dialog: $command: $out"
done

# a reply of "fixed in" gets no exemption: pi passes no typed-command check
out=$(run '{"toolName":"bash","input":{"command":"gh pr-review comments reply --pr 7 -R o/r --thread-id PRRT_x --body '"'"'fixed in abcdef1'"'"'"}}' "$UI" true) || fail "the extension crashed on a fixed-in reply"
[ "$(field "$out" '.shown.length')" = 1 ] || fail "a fixed-in reply must go through the dialog: $out"

# §gh-api-pr-text-deny: a gh api write of pull request text is blocked with the declared command, dialog or not
API_PR='{"toolName":"bash","input":{"command":"gh api repos/o/r/pulls -f title=t -f head=h -f base=b"}}'
for ctx in "$UI" "$NO_UI"; do
  out=$(run "$API_PR" "$ctx" true) || fail "the extension crashed on a gh api pull request write"
  expect "a gh api pull request write is blocked" '"block":true' "$out"
  expect "the reason names the declared command" "gh pr create" "$out"
  expect "the reason says gh api is not the way" "is not the declared way" "$out"
  expect "no dialog was tried" '"shown":[]' "$out"
done
API_GQL='{"toolName":"bash","input":{"command":"gh api graphql -f query='"'"'mutation { mergePullRequest(input: {}) { clientMutationId } }'"'"'"}}'
out=$(run "$API_GQL" "$UI" true) || fail "the extension crashed on a graphql merge"
expect "a graphql merge is blocked with its command" "gh pr merge" "$out"
expect "and no dialog was tried" '"shown":[]' "$out"
API_DELETE='{"toolName":"bash","input":{"command":"gh api -X DELETE repos/o/r/issues/comments/9"}}'
out=$(run "$API_DELETE" "$UI" true) || fail "the extension crashed on a comment delete"
[ "$(field "$out" '.shown.length')" = 1 ] || fail "a comment delete keeps the dialog: $out"

API_TITLE='{"toolName":"bash","input":{"command":"gh api graphql -f '"'"'query=mutation { updateIssue(input: {title: \"createPullRequest\"}) { id } }'"'"'"}}'
out=$(run "$API_TITLE" "$UI" true) || fail "the extension crashed on a string value naming a mutation"
expect "a string value naming a mutation is not blocked" '"result":null' "$out"
API_MIXED='{"toolName":"bash","input":{"command":"gh api graphql -f '"'"'query=mutation { addComment(input: {}) { id } addReaction(input: {}) { id } }'"'"'"}}'
out=$(run "$API_MIXED" "$UI" true) || fail "the extension crashed on a mixed mutation"
[ "$(field "$out" '.shown.length')" = 1 ] || fail "a mixed mutation keeps the dialog: $out"
API_PR_MIXED='{"toolName":"bash","input":{"command":"gh api graphql -f '"'"'query=mutation { createPullRequest(input: {}) { id } addReaction(input: {}) { id } }'"'"'"}}'
out=$(run "$API_PR_MIXED" "$UI" true) || fail "the extension crashed on a mixed pull request mutation"
[ "$(field "$out" '.shown.length')" = 1 ] || fail "a mixed pull request mutation shows the dialog: $out"

# the adapter depends on no Claude Code member
if grep -n "smith-ctx-claude" "$EXTENSION" > /dev/null; then fail "the pi extension names smith-ctx-claude"; fi

# pi loads the extension with its own loader (skipped when pi is not installed)
. "$HERE/../../../tools/test/helpers/pi-loader.sh"
pi_loads "$EXTENSION"; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac

echo "PASS: pi external-write-guard$loaded"
