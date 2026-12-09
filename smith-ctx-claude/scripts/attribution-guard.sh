#!/usr/bin/env bash
input=$(cat)
if ! command -v node >/dev/null 2>&1; then
    subject=$(printf '%s' "$input" | jq -r '(.tool_input.command // .tool_name) // empty' 2>/dev/null) || subject="$input"
    [[ "$subject" == *git* || "$subject" == *gh* || "$subject" == *slack_send_message_draft* ]] || exit 0
    echo "attribution-guard: node not found, so the call is blocked" >&2
    exit 2
fi
# Standard error is captured so the guard's own words are kept and the reader's
# note can be told from a crash: both end node with status 1.
{ err=$(printf '%s' "$input" | node "$(dirname "$0")/attribution-guard.mjs" 2>&1 1>&3 3>&-); } 3>&1
status=$?
[[ -z "$err" ]] || printf '%s\n' "$err" >&2
# Input the reader rejects is not a guard failure: status 1 lets the call
# proceed and shows the hook as failed; status 2 would block it.
if [[ $status -eq 1 && "$err" == *"hook input unreadable: "* ]]; then
    exit 1
fi
if [[ $status -ne 0 && $status -ne 2 ]]; then
    echo "attribution-guard: the guard failed (exit $status), so the call is blocked" >&2
    exit 2
fi
exit "$status"
