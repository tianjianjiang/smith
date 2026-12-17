#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
EXTENSION="$ROOT/smith-ctx-pi/scripts/skill-claim-lint.mjs"
CORE="$ROOT/smith-skills/scripts/lib/skill-claims.mjs"
. "$ROOT/tools/test/helpers/pi-extension.sh"
. "$ROOT/tools/test/helpers/pi-loader.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/skill-claim-lint.mjs does not exist"

# fields LAST_MESSAGE [LOADED_SKILL]: the context of a settle whose last assistant message is given; pi lists
# smith-git, smith-ship and smith-guidance as skills, and the branch holds a full read of LOADED_SKILL when given
fields() {
  node -e '
    const names = ["smith-git", "smith-ship", "smith-guidance"];
    const commands = names.map((name) => ({ name: "skill:" + name, source: "skill", sourceInfo: { path: "/skills/" + name + "/SKILL.md" } }));
    const branch = [{ type: "message", message: { role: "user", content: "go" } }];
    if (process.argv[2]) {
      branch.push({ type: "message", message: { role: "assistant", content: [{ type: "toolCall", id: "c1", name: "read", arguments: { path: "/skills/" + process.argv[2] + "/SKILL.md" } }] } });
      branch.push({ type: "message", message: { role: "toolResult", toolCallId: "c1", toolName: "read", isError: false, content: [{ type: "text", text: "body" }] } });
    }
    branch.push({ type: "message", message: { role: "assistant", content: [{ type: "text", text: process.argv[1] }] } });
    console.log(JSON.stringify({ hasUI: true, cwd: "/work", commands, branch }));
  ' "$1" "${2:-}"
}
settle() { # fields
  node -e 'console.log(JSON.stringify({ event: "agent_before_settle", payload: { entries: [{ type: "custom", customType: "kept" }] }, fields: JSON.parse(process.argv[1]) }))' "$1"
}
run() { pi_steps "$EXTENSION" "[$(printf '%s' "$1" | paste -sd, -)]"; }

# §continue: a claim of a skill of this repository that is not loaded: one continuation with one message
out=$(run "$(settle "$(fields 'using @smith-git (commit)')")") || fail "crashed on a claim"
[ "$(pi_field "$out" '.[0].result.continue')" = true ] || fail "an unloaded claim continues the run: $out"
[ "$(pi_field "$out" '.[0].result.entries.length')" = 2 ] || fail "the entries proposed so far stay and one is added: $out"
[ "$(pi_field "$out" '.[0].result.entries[0].customType')" = kept ] || fail "the earlier entry stays first: $out"
[ "$(pi_field "$out" '.[0].result.entries[1].type')" = custom_message ] || fail "the added entry is a custom message: $out"
[ "$(pi_field "$out" '.[0].result.entries[1].customType')" = skill-claim-lint ] || fail "the custom type is wrong: $out"
[ "$(pi_field "$out" '.[0].result.entries[1].content')" = 'skill-claim-lint: the last message says "using @smith-git" but that skill was not loaded in this session. Read the whole SKILL.md of @smith-git with the read tool and act on what it directs, or take the claim back.' ] || fail "the continuation text is wrong: $out"
out=$(run "$(settle "$(fields 'using @smith-git, @smith-ship (push)')")") || fail "crashed on two claims"
pi_expect "two skills" 'says "using @smith-git, @smith-ship" but those skills were not loaded in this session. Read the whole SKILL.md of @smith-git, @smith-ship with the read tool and act on what they direct, or take the claim back.' "$(pi_field "$out" '.[0].result.entries[1].content')"

# §once: a settle that follows the continuation in the same run never continues again; a later run may
out=$(run "$(settle "$(fields 'using @smith-git (commit)')"; settle "$(fields 'using @smith-git (commit)')"; node -e 'console.log(JSON.stringify({ event: "agent_settled", payload: { aborted: false }, fields: { hasUI: true } }))'; settle "$(fields 'using @smith-git (commit)')")") || fail "crashed on a sequence"
[ "$(pi_field "$out" '.[0].result.continue')" = true ] || fail "the first settle continues: $out"
[ "$(pi_field "$out" '.[1].result')" = null ] || fail "the settle after the continuation does not continue again: $out"
[ "$(pi_field "$out" '.[3].result.continue')" = true ] || fail "a later run is judged again: $out"

# §loaded: a full read of the skill, or a claim the message does not make, or a negated claim, says nothing
out=$(run "$(settle "$(fields 'using @smith-git (commit)' smith-git)")") || fail "crashed with the skill loaded"
[ "$(pi_field "$out" '.[0].result')" = null ] || fail "a loaded skill is no finding: $out"
for message in 'done' 'not using @smith-git (x)' 'using @smith-guidance (x)'; do
  out=$(run "$(settle "$(fields "$message")")") || fail "crashed on: $message"
  if [ "$message" = 'using @smith-guidance (x)' ]; then
    [ "$(pi_field "$out" '.[0].result.continue')" = true ] || fail "in pi no skill is loaded by the entry file: $out"
  else
    [ "$(pi_field "$out" '.[0].result')" = null ] || fail "no finding for: $message: $out"
  fi
done

# §other-names: a name that is no skill of this repository only gets a notice, with no continuation
out=$(run "$(settle "$(fields 'using @made-up-skill (x)')")") || fail "crashed on an unknown name"
[ "$(pi_field "$out" '.[0].result')" = null ] || fail "an unknown name does not continue the run: $out"
[ "$(pi_field "$out" '.[0].notices[0].message')" = 'skill-claim-lint: the last message says "using @made-up-skill", which no read or skill command in this session loaded. If that names a skill, read its SKILL.md.' ] || fail "the notice is wrong: $out"

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_(CONFIG|PROJECT)|Skill tool' "$EXTENSION" "$CORE" > /dev/null; then fail "the extension or the core names Claude Code or its tool"; fi

pi_loads "$EXTENSION" agent_before_settle; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: pi skill-claim-lint$loaded"
