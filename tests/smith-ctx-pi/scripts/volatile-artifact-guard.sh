#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
EXTENSION="$ROOT/smith-ctx-pi/scripts/volatile-artifact-guard.mjs"
CORE="$ROOT/smith-removal/scripts/lib/volatile-paths.mjs"
. "$ROOT/tools/test/helpers/pi-extension.sh"
. "$ROOT/tools/test/helpers/pi-loader.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/volatile-artifact-guard.mjs does not exist"

# branch CALLS_JSON: the context fields of a session whose assistant made those tool calls
branch_of() {
  node -e '
    const calls = JSON.parse(process.argv[1]).map((call, index) => ({ type: "toolCall", id: "c" + index, name: call[0], arguments: call[1] }));
    console.log(JSON.stringify({ hasUI: process.argv[2] !== "noui", cwd: "/work", branch: [{ type: "message", message: { role: "assistant", content: calls } }] }));
  ' "$1" "${2:-ui}"
}
settle() { node -e 'console.log(JSON.stringify({ event: "agent_before_settle", payload: { entries: [] }, fields: JSON.parse(process.argv[1]) }))' "$1"; }
run() { pi_steps "$EXTENSION" "[$(printf '%s' "$1" | paste -sd, -)]"; }
HOME_DIR="$HOME"

# §notify: files written under the volatile prefixes are listed once, at the settle, and nothing continues
CALLS='[["write",{"path":"/tmp/a.txt","content":"x"}],["bash",{"command":"cp x /private/tmp/b.txt && ls"}],["bash",{"command":"cat /tmp/c.txt"}],["write",{"path":"/home/ok.txt","content":"x"}],["edit",{"path":"/tmp/d.txt","edits":[]}]]'
out=$(run "$(settle "$(branch_of "$CALLS")")") || fail "crashed on writes"
[ "$(pi_field "$out" '.[0].result')" = null ] || fail "the advisory continues nothing: $out"
[ "$(pi_field "$out" '.[0].notices.length')" = 1 ] || fail "one notice is expected: $out"
[ "$(pi_field "$out" '.[0].notices[0].message')" = "volatile-artifact-guard: this session wrote 3 file(s) under volatile prefixes (/tmp, ~/Downloads): /tmp/a.txt, /private/tmp/b.txt, /tmp/d.txt. These are deleted without warning. Move anything durable to a persistent path before you stop." ] || fail "the notice is wrong: $out"
[ "$(pi_field "$out" '.[0].notices[0].level')" = warning ] || fail "the level must be warning: $out"
if printf '%s' "$out" | grep -qE 'smith-checkpoint|CLAUDE_JOB_DIR'; then fail "the pi notice names a Claude Code command or variable: $out"; fi

# §once: the same list is not said twice, a longer list is
CALLS2='[["write",{"path":"/tmp/a.txt","content":"x"}],["write",{"path":"/tmp/e.txt","content":"x"}]]'
out=$(run "$(settle "$(branch_of '[["write",{"path":"/tmp/a.txt","content":"x"}]]')"; settle "$(branch_of '[["write",{"path":"/tmp/a.txt","content":"x"}]]')"; settle "$(branch_of "$CALLS2")")") || fail "crashed on a sequence"
[ "$(pi_field "$out" '.[0].notices.length')" = 1 ] || fail "the first settle speaks: $out"
[ "$(pi_field "$out" '.[1].notices.length')" = 0 ] || fail "the same list is not said twice: $out"
pi_expect "a longer list is said" "wrote 2 file(s)" "$(pi_field "$out" '.[2].notices[0].message')"

# §downloads: the Downloads folder of the user counts
DOWNLOADS=$(node -e 'console.log(JSON.stringify([["write", { path: process.argv[1] + "/Downloads/x.bin", content: "x" }], ["bash", { command: "mv a ~/Downloads/y.bin" }]]))' "$HOME_DIR")
out=$(run "$(settle "$(branch_of "$DOWNLOADS")")") || fail "crashed on Downloads"
pi_expect "both Downloads spellings" "$HOME_DIR/Downloads/x.bin, ~/Downloads/y.bin" "$(pi_field "$out" '.[0].notices[0].message')"

# §spared: no volatile write, reads, no UI
out=$(run "$(settle "$(branch_of '[["write",{"path":"/x/durable.txt","content":"x"}],["read",{"path":"/tmp/a.txt"}]]')")") || fail "crashed on clean calls"
[ "$(pi_field "$out" '.[0].notices.length')" = 0 ] || fail "no notice without a volatile write: $out"
out=$(run "$(settle "$(branch_of "$CALLS" noui)")") || fail "crashed without a UI"
[ "$(pi_field "$out" '.[0].notices.length')" = 0 ] || fail "without a UI nothing is notified: $out"
[ "$(pi_field "$out" '.[0].result')" = null ] || fail "without a UI nothing continues: $out"

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_' "$EXTENSION" "$CORE" > /dev/null; then fail "the extension or the core names Claude Code"; fi

pi_loads "$EXTENSION" agent_before_settle; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: pi volatile-artifact-guard$loaded"
