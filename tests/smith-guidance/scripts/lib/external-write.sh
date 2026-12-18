#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../../tools/test/helpers/scratch.sh"
ROOT="$HERE/../../../.."
LIB="$ROOT/smith-guidance/scripts/lib"

WORK=$(scratch_folder)
TMPDIR="$WORK/tmp"
mkdir "$TMPDIR"
export TMPDIR
fail() { echo "FAIL: $1"; exit 1; }

# Runs JavaScript with the core's modules imported from $1 (a lib folder).
js() {
  lib="$1"
  shift
  node --input-type=module -e "
    import { classifyCall, loadTokenizer } from '$lib/external-write.mjs';
    import { previewText, askReason, dictatedReason, deniedReason } from '$lib/write-preview.mjs';
    import * as approval from '$lib/write-approval.mjs';
    const tokenizer = await loadTokenizer();
    const bash = (command, cwd = '/') => ({ cwd, toolName: 'Bash', toolInput: { command } });
    const preview = (call, options = {}) => {
      const write = classifyCall(call, { tokenizer, ...options });
      return write ? previewText(write, call) : 'NOT A WRITE';
    };
    $*
  "
}
expect() { # name expected-substring actual
  printf '%s' "$3" | grep -q -F -e "$2" || fail "$1: expected '$2' in: $3"
}
expect_not() {
  printf '%s' "$3" | grep -q -F -e "$2" && fail "$1: did not expect '$2' in: $3"
  return 0
}

# §neutral-core: the core names nothing of a Claude Code member and runs alone
if grep -rn "smith-ctx-claude" "$LIB"/*.mjs > "$WORK/named"; then fail "the core names smith-ctx-claude: $(cat "$WORK/named")"; fi
ALONE="$WORK/alone"
mkdir -p "$ALONE/smith-guidance/scripts/lib" "$ALONE/smith-git/scripts/lib"
cp "$LIB"/*.mjs "$ALONE/smith-guidance/scripts/lib/"
cp "$ROOT/smith-git/scripts/lib/git-run.mjs" "$ROOT/smith-git/scripts/lib/git-command-tokenizer.mjs" "$ALONE/smith-git/scripts/lib/"
got=$(js "$ALONE/smith-guidance/scripts/lib" 'console.log(preview(bash("gh pr comment 7 --body hi")))') || fail "the core does not run without smith-ctx-claude"
expect "the core runs alone" "External write: gh pr comment" "$got"

# §preview
got=$(js "$LIB" 'console.log(preview(bash("gh pr-review review --add-comment --pr 7 --review-id R --path a.js --line 3 --body \"Some text\"")))')
expect "flag and target are named together" "Target: --line 3" "$got"
expect "the review id is a target" "Target: --review-id R" "$got"
expect "the text is shown" "Text: Some text" "$got"
expect "the exact call is shown" "Call: {" "$got"
got=$(js "$LIB" 'console.log(preview(bash("gh pr review 7 --approve")))')
expect "an action is named" "Action: the action approve" "$got"
got=$(js "$LIB" 'console.log(preview(bash("gh api -X DELETE repos/o/r/issues/comments/9")))')
expect "a gh api method is named" "Action: the method DELETE" "$got"
expect "a gh api endpoint is a target" "Target: 'repos/o/r/issues/comments/9'" "$got"
got=$(js "$LIB" 'console.log(preview(bash("gh pr comment 7 --body \"" + "x".repeat(5000) + "\"")))')
[ "$(printf '%s' "$got" | tr -cd x | wc -c)" -ge 5000 ] || fail "a long text must be shown in full"
got=$(js "$LIB" 'console.log(preview({ cwd: "/", toolName: "mcp__plugin_Notion_notion__notion-update-page", toolInput: { page_id: "12345678-90ab-cdef-1234-567890abcdef", command: "replace_content", new_str: "hello team" } }))')
expect "an MCP write shows its text" "Text: hello team" "$got"
expect "an MCP write shows its target" "Target: '12345678-90ab-cdef-1234-567890abcdef'" "$got"
got=$(js "$LIB" 'console.log(preview(bash("gh pr view 7")))')
expect "a read is not a write" "NOT A WRITE" "$got"

# §cannot-check
got=$(js "$LIB" 'console.log(preview(bash("gh pr comment 7 --body \"\$(cat body.md)\"")))')
expect "an expansion says why" "Not fully checked: a body or target built by shell expansion" "$got"
expect "and still shows the call" "Call: {" "$got"
got=$(js "$LIB" 'console.log(preview(bash("gh pr comment 7 --editor --body hi")))')
expect "an unknown flag says why" "the flag '--editor'" "$got"
got=$(js "$LIB" 'console.log(preview({ cwd: "/", toolName: "mcp__plugin_Notion_notion__notion-update-page", toolInput: {} }))')
expect "a call with no payload says so" "carries no text or target" "$got"

# single-quoted text is literal and double-quoted text with an expansion is not
got=$(js "$LIB" "console.log(preview(bash(\"gh pr comment 7 --body 'use \`foo()\` for \$5'\")))")
expect_not "single-quoted backticks are literal" "Not fully checked" "$got"
expect "and shown" 'Text: use `foo()` for $5' "$got"

# §ship-exemption: the core applies it only when told that a typed command exists
REPO="$WORK/repo"
git init -q "$REPO"
git -C "$REPO" -c user.name=test -c user.email=test@example.invalid -c commit.gpgsign=false commit -q --allow-empty -m init
SHA=$(git -C "$REPO" rev-parse --short HEAD)
mkdir "$WORK/bin"
printf '#!/bin/sh\nprintf "Bot\\n"\n' > "$WORK/bin/gh"
chmod +x "$WORK/bin/gh"
REPLY="gh pr-review comments reply --pr 7 -R o/r --thread-id PRRT_x --body 'fixed in $SHA'"
got=$(PATH="$WORK/bin:$PATH" js "$LIB" "console.log(preview(bash(\"$REPLY\", \"$REPO\"), { shipOrReviewTyped: () => true }))")
expect "a typed ship command exempts the reply" "NOT A WRITE" "$got"
got=$(PATH="$WORK/bin:$PATH" js "$LIB" "console.log(preview(bash(\"$REPLY\", \"$REPO\"), { shipOrReviewTyped: () => false }))")
expect "no typed ship command, no exemption" "External write: gh pr-review comments reply" "$got"
got=$(PATH="$WORK/bin:$PATH" js "$LIB" "console.log(preview(bash(\"$REPLY\", \"$REPO\")))")
expect "a harness without a transcript gets no exemption" "External write: gh pr-review comments reply" "$got"

# the preview keeps the text as written, and a Payload line binds the approval to it
printf 'first line\n\n    second line\n' > "$WORK/body.md"
got=$(js "$LIB" 'console.log(preview(bash("gh pr comment 7 --body-file body.md", "'"$WORK"'")).includes("Text:\nfirst line\n\n    second line\n"))')
[ "$got" = true ] || fail "a multi-line text must be shown with its line breaks and indentation"
got=$(js "$LIB" 'console.log(preview(bash("gh pr comment 7 --body-file body.md", "'"$WORK"'")).split("\n").filter((l) => l.startsWith("Payload: ")).length)')
[ "$got" = 1 ] || fail "the preview must hold one Payload line (got $got)"
got=$(js "$LIB" '
  const call = bash("gh pr comment 7 --body-file body.md", "'"$WORK"'");
  const first = approval.bindingFromQuestion(preview(call));
  const same = approval.bindingFromQuestion(preview(call));
  const fs = await import("node:fs");
  fs.writeFileSync("'"$WORK"'/body.md", "changed\n");
  const changed = approval.bindingFromQuestion(preview(call));
  console.log([first !== null, first === same, first !== changed].join());')
[ "$got" = "true,true,true" ] || fail "the binding must follow the file text (got $got)"
got=$(js "$LIB" 'console.log(approval.bindingFromQuestion("Call: {\"cwd\":\"/\",\"tool_name\":\"T\",\"tool_input\":{}}"))')
[ "$got" = null ] || fail "a question with no Payload line must not bind (got $got)"

# an MCP tool is recognised by its tool part, so a call can gain a dialog and never lose one
got=$(js "$LIB" '
  const names = [
    "mcp__plugin_slack_slack__slack_send_message", "mcp__slack__slack_send_message", "mcp__my-slack__slack_create_canvas",
    "mcp__plugin_Notion_notion__notion-update-page", "mcp__notion__notion-update-page",
    "mcp__plugin_atlassian_atlassian__editJiraIssue", "mcp__atlassian__editJiraIssue",
  ];
  const matched = names.map((toolName) => classifyCall({ cwd: "/", toolName, toolInput: {} }, { tokenizer }) !== null);
  console.log(matched.join());')
[ "$got" = "true,true,true,true,true,true,true" ] || fail "every server name of a write tool must match (got $got)"
got=$(js "$LIB" '
  const names = ["mcp__slack__slack_read_canvas", "mcp__slack__slack_send_message_draft", "mcp__notion__notion-fetch", "mcp__atlassian__getJiraIssue", "slack_send_message", "mcp__slack"];
  console.log(names.map((toolName) => classifyCall({ cwd: "/", toolName, toolInput: {} }, { tokenizer }) !== null).join());')
[ "$got" = "false,false,false,false,false,false" ] || fail "reads, drafts and non-MCP names must not match (got $got)"
got=$(js "$LIB" 'console.log(preview({ cwd: "/", toolName: "mcp__notion__notion-update-page", toolInput: { page_id: "12345678-90ab-cdef-1234-567890abcdef", command: "replace_content", new_str: "hello team" } }))')
expect "a signature applies whatever the server is named" "Text: hello team" "$got"

# §dictated form
got=$(js "$LIB" 'const call = bash("gh pr comment 7 --body hi"); console.log(dictatedReason(classifyCall(call, { tokenizer }), call, "AskUserQuestion"))')
expect "the dictated form names the tool" "AskUserQuestion" "$got"
expect "the dictated form names both labels" '"Approve once" and "Do not run"' "$got"

# the call text does not depend on key order or on the order the host lists fields
got=$(js "$LIB" 'console.log(approval.callText({ cwd: "/", toolName: "T", toolInput: { b: 1, a: { d: 1, c: 2 } } }) === approval.callText({ toolInput: { a: { c: 2, d: 1 }, b: 1 }, toolName: "T", cwd: "/" }))')
[ "$got" = true ] || fail "the call text must not depend on key order"
got=$(js "$LIB" 'console.log(approval.callText({ cwd: "/", toolName: "T", toolInput: { a: 1 } }) === approval.callText({ cwd: "/", toolName: "T", toolInput: { a: 2 } }))')
[ "$got" = false ] || fail "a changed field must change the call text"

# §approval-once through the store
got=$(js "$LIB" 'approval.recordApproval("sess", "call-a"); console.log([approval.consumeApproval("sess", "call-b"), approval.consumeApproval("other", "call-a"), approval.consumeApproval("sess", "call-a"), approval.consumeApproval("sess", "call-a")].join())')
[ "$got" = "false,false,true,false" ] || fail "the store must match one call, one session, once (got $got)"
mode=$(stat -c '%a' "$TMPDIR/smith-external-write-approvals/sess" 2>/dev/null || stat -f '%Lp' "$TMPDIR/smith-external-write-approvals/sess")
[ "$mode" = 700 ] || fail "the session folder must be private (mode $mode)"
[ "$(ls "$TMPDIR/smith-external-write-approvals/sess" | grep -c '\.used$')" = 1 ] || fail "a consumed approval must be renamed, not erased"

# §gh-api-pr-text-deny: the core says which commands to use instead; every harness's adapter reads the same field
got=$(js "$LIB" 'const w = classifyCall(bash("gh api repos/o/r/pulls -f title=t"), { tokenizer }); console.log(w.denials.map((d) => d.subject + "|" + d.command).join(";"))')
expect "a pull request create is denied with its subject" "gh api repos/o/r/pulls|gh pr create" "$got"
got=$(js "$LIB" 'console.log(deniedReason(classifyCall(bash("gh api repos/o/r/pulls -f title=t"), { tokenizer })))')
expect "the denied reason names the subject" "External write 'gh api repos/o/r/pulls' blocked: gh api is not the declared way to create pull request text." "$got"
expect "the denied reason names the command" "Use gh pr create --title " "$got"
expect "the denied reason names the declaring file" "(declared in smith-style/scripts/attribution-signatures.json)" "$got"
got=$(js "$LIB" 'console.log(String(classifyCall(bash("gh api -X DELETE repos/o/r/issues/comments/9"), { tokenizer }).denials))')
[ "$got" = "undefined" ] || fail "a delete has no declared command and must not be denied (got $got)"
got=$(js "$LIB" 'console.log(String(classifyCall(bash("gh pr comment 7 --body hi"), { tokenizer }).denials))')
[ "$got" = "undefined" ] || fail "a gh pr comment must not be denied (got $got)"
got=$(js "$LIB" 'console.log(String(classifyCall(bash("gh api graphql -f '"'"'query=mutation { addComment(input: {}) { id } addReaction(input: {}) { id } }'"'"'"), { tokenizer }).denials))')
[ "$got" = "undefined" ] || fail "a mutation mixing a declared and an unlisted name must not be denied (got $got)"
got=$(js "$LIB" 'console.log(classifyCall(bash("gh api graphql -f '"'"'query=mutation Add($b: String!) { x: createPullRequest(input: {}) { id } }'"'"'"), { tokenizer }).denials[0].command)')
expect "an aliased named mutation is denied" "gh pr create" "$got"
got=$(js "$LIB" 'const w = classifyCall(bash("gh api graphql -f '"'"'query=mutation { createPullRequest(input: {}) { id } addReaction(input: {}) { id } }'"'"'"), { tokenizer }); console.log(w ? String(w.denials) : "SILENT")')
[ "$got" = "undefined" ] || fail "createPullRequest with an unlisted field must ask, not deny and not stay silent (got $got)"

echo "PASS: external-write core"
