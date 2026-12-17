#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
EXTENSION="$ROOT/smith-ctx-pi/scripts/skill-load-gate.mjs"
CORE="$ROOT/smith-guidance/scripts/lib/skill-gate.mjs"
. "$ROOT/tools/test/helpers/pi-extension.sh"
. "$ROOT/tools/test/helpers/pi-loader.sh"

fail() { echo "FAIL: $1"; exit 1; }
[ -f "$EXTENSION" ] || fail "smith-ctx-pi/scripts/skill-load-gate.mjs does not exist"

# fields NAME...: the context fields with a session in which the named skills were
# read in full (a read call and its result), pi listing smith-git, smith-ship and smith-skills
fields() { # JSON of the branch, hasUI
  node -e '
    const names = ["smith-git", "smith-ship", "smith-skills", "smith-slack", "smith-gh-pr"];
    const commands = names.map((name) => ({ name: "skill:" + name, source: "skill", sourceInfo: { path: "/skills/" + name + "/SKILL.md" } }));
    console.log(JSON.stringify({ hasUI: process.argv[2] === "ui", cwd: "/work", commands, branch: JSON.parse(process.argv[1]) }));
  ' "$1" "$2"
}
read_in_full() { # skill name, optional extra arguments JSON, optional isError
  node -e '
    const [name, extra, isError] = process.argv.slice(1);
    const id = "call-" + name;
    console.log(JSON.stringify([
      { type: "message", message: { role: "assistant", content: [{ type: "toolCall", id, name: "read", arguments: { path: "/skills/" + name + "/SKILL.md", ...JSON.parse(extra || "{}") } }] } },
      { type: "message", message: { role: "toolResult", toolCallId: id, toolName: "read", isError: isError === "error", content: [{ type: "text", text: "body" }] } },
    ]));
  ' "$1" "$2" "$3"
}
event() { node -e 'console.log(JSON.stringify({ toolName: process.argv[1], toolCallId: "t1", input: JSON.parse(process.argv[2]) }))' "$1" "$2"; }
EMPTY='[]'

# §deny: a governed action while its skill is not loaded
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$(fields "$EMPTY" ui)") || fail "crashed on a commit"
[ "$(pi_field "$out" .result.block)" = true ] || fail "a commit without smith-git loaded must be blocked: $out"
pi_expect "the reason names the action and the skill" "skill-load-gate: git commit is governed by @smith-git, not loaded in this session." "$(pi_field "$out" .result.reason)"
pi_expect "the reason says how to load it in pi" "Read the whole SKILL.md of @smith-git with the read tool, then run the action again in a later message." "$(pi_field "$out" .result.reason)"
if printf '%s' "$out" | grep -q 'Skill tool'; then fail "the pi reason must not name the Claude Code Skill tool: $out"; fi
[ "$(pi_field "$out" '.confirms.length')" = 0 ] || fail "a deny opens no dialog: $out"
pi_expect "the notify line" "skill-load-gate blocked: git commit, while its skill is not loaded" "$(pi_field "$out" '.notices[0].message')"
pi_expect "registers tool_call" '"registered":["tool_call"]' "$out"
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git push origin feat/x')" "$(fields "$EMPTY" noui)") || fail "crashed on a push"
[ "$(pi_field "$out" .result.block)" = true ] || fail "a push without its skills loaded must be blocked without a UI: $out"
pi_expect "a push is governed by two skills" "@smith-git, @smith-ship" "$(pi_field "$out" .result.reason)"
[ "$(pi_field "$out" '.notices.length')" = 0 ] || fail "without a UI nothing is notified: $out"

# a tool rule: a write of a SKILL.md, and an MCP message
out=$(pi_run "$EXTENSION" "$(event write '{"path":"/repo/smith-x/SKILL.md","content":"x"}')" "$(fields "$EMPTY" ui)") || fail "crashed on a skill write"
pi_expect "a SKILL.md write needs smith-skills" "skill file write is governed by @smith-skills" "$(pi_field "$out" .result.reason)"
out=$(pi_run "$EXTENSION" "$(event mcp__slack__slack_send_message '{"channel_id":"C1","message":"hi"}')" "$(fields "$EMPTY" ui)") || fail "crashed on a Slack message"
pi_expect "a Slack message needs smith-slack" "is governed by @smith-slack" "$(pi_field "$out" .result.reason)"
out=$(pi_run "$EXTENSION" "$(event write '{"path":"/repo/notes.txt","content":"x"}')" "$(fields "$EMPTY" ui)") || fail "crashed on another write"
pi_expect "another file is free" '"result":null' "$out"

# §loaded: a full read of the skill file whose result is not an error
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$(fields "$(read_in_full smith-git)" ui)") || fail "crashed with smith-git loaded"
pi_expect "a full read loads the skill" '"result":null' "$out"

# a read with an offset or a limit, a failed read and a read of another skill load nothing
for branch in "$(read_in_full smith-git '{"offset":5}')" "$(read_in_full smith-git '{"limit":20}')" "$(read_in_full smith-git '{}' error)" "$(read_in_full smith-ship)"; do
  out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$(fields "$branch" ui)") || fail "crashed on a partial load"
  [ "$(pi_field "$out" .result.block)" = true ] || fail "a partial, failed or other read must not load smith-git: $branch"
done

# pi's read tool drops a leading @ from a path: that read loads the skill too
AT=$(read_in_full smith-git | node -e 'const b = JSON.parse(require("fs").readFileSync(0, "utf8")); b[0].message.content[0].arguments.path = "@" + b[0].message.content[0].arguments.path; console.log(JSON.stringify(b))')
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$(fields "$AT" ui)") || fail "crashed on an @ path"
pi_expect "a read of an @ path loads the skill" '"result":null' "$out"

# the spellings of a path that pi accepts load the skill alike: @path and file://path; a file URL of another skill and a
# malformed one load nothing and do not throw
with_path() { # branch-json, new path
  printf '%s' "$1" | node -e 'const b = JSON.parse(require("fs").readFileSync(0, "utf8")); b[0].message.content[0].arguments.path = process.argv[1]; console.log(JSON.stringify(b))' "$2"
}
FILE_URL=$(with_path "$(read_in_full smith-git)" "file:///skills/smith-git/SKILL.md")
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$(fields "$FILE_URL" ui)") || fail "crashed on a file URL"
pi_expect "a read of a file URL loads the skill" '"result":null' "$out"
AT_URL=$(with_path "$(read_in_full smith-git)" "@file:///skills/smith-git/SKILL.md")
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$(fields "$AT_URL" ui)") || fail "crashed on an @ file URL"
pi_expect "an @ before a file URL is dropped first, as pi does" '"result":null' "$out"
OTHER_URL=$(with_path "$(read_in_full smith-git)" "file:///skills/smith-ship/SKILL.md")
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$(fields "$OTHER_URL" ui)") || fail "crashed on a file URL of another skill"
[ "$(pi_field "$out" .result.block)" = true ] || fail "a file URL of another skill must not load smith-git: $out"
for bad in "file://%zz/skills/smith-git/SKILL.md" "file://remote-host/skills/smith-git/SKILL.md" "file:///"; do
  MALFORMED=$(with_path "$(read_in_full smith-git)" "$bad")
  out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$(fields "$MALFORMED" ui)") || fail "crashed on a malformed file URL: $bad"
  [ "$(pi_field "$out" .result.block)" = true ] || fail "a malformed file URL must load nothing ($bad): $out"
  if printf '%s' "$out" | grep -q 'the guard failed'; then fail "a malformed file URL must not make the guard fail ($bad): $out"; fi
done

# pi turns a no-break or other Unicode space of a path into an ASCII space first, and it does not trim:
# a skill registered under a folder with a space loads through a no-break space, a padded path loads nothing
SPACED=$(fields "$(with_path "$(read_in_full smith-git)" "$(printf '/skills/smith\302\240git/SKILL.md')")" ui | sed 's#/skills/smith-git/SKILL.md#/skills/smith git/SKILL.md#')
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$SPACED") || fail "crashed on a path with a no-break space"
pi_expect "a no-break space reads as the ASCII space of the registered path" '"result":null' "$out"
PADDED=$(with_path "$(read_in_full smith-git)" " /skills/smith-git/SKILL.md")
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$(fields "$PADDED" ui)") || fail "crashed on a padded path"
[ "$(pi_field "$out" .result.block)" = true ] || fail "pi does not trim a path, so a padded path must load nothing: $out"
NBSP_URL=$(fields "$(with_path "$(read_in_full smith-git)" "$(printf 'file:///skills/smith\302\240git/SKILL.md')")" ui | sed 's#/skills/smith-git/SKILL.md#/skills/smith git/SKILL.md#')
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$NBSP_URL") || fail "crashed on a file URL with a no-break space"
pi_expect "the space is normalised before the URL is converted" '"result":null' "$out"

# the registered path is a literal file name, not a read argument: a skill registered under a folder with a no-break
# space is not credited by a read of the ASCII-space sibling, and pi reads that sibling for a no-break space too
NBSP_REGISTERED=$(fields "$(read_in_full smith-git)" ui | sed "s#/skills/smith-git/SKILL.md#$(printf '/skills/smith\302\240git')/SKILL.md#")
ASCII_READ=$(with_path "$(read_in_full smith-git)" "/skills/smith git/SKILL.md")
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$(printf '%s' "$NBSP_REGISTERED" | node -e 'const f = JSON.parse(require("fs").readFileSync(0, "utf8")); f.branch = JSON.parse(process.argv[1]); console.log(JSON.stringify(f))' "$ASCII_READ")") || fail "crashed on a registry with a no-break space"
[ "$(pi_field "$out" .result.block)" = true ] || fail "a read of the ASCII-space sibling must not credit a skill registered under a no-break space: $out"
NBSP_READ=$(with_path "$(read_in_full smith-git)" "$(printf '/skills/smith\302\240git/SKILL.md')")
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$(printf '%s' "$NBSP_REGISTERED" | node -e 'const f = JSON.parse(require("fs").readFileSync(0, "utf8")); f.branch = JSON.parse(process.argv[1]); console.log(JSON.stringify(f))' "$NBSP_READ")") || fail "crashed on a no-break read of a no-break registry"
[ "$(pi_field "$out" .result.block)" = true ] || fail "pi reads the ASCII-space sibling for a no-break space, so the registered file is not read: $out"

# pi drops a null optional argument, so offset null and limit null are a full read; 0 is a value
NULLS=$(read_in_full smith-git '{"offset":null,"limit":null}')
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$(fields "$NULLS" ui)") || fail "crashed on null arguments"
pi_expect "null offset and limit are omitted arguments" '"result":null' "$out"
ZERO=$(read_in_full smith-git '{"offset":0}')
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$(fields "$ZERO" ui)") || fail "crashed on offset 0"
[ "$(pi_field "$out" .result.block)" = true ] || fail "offset 0 is a value, so the read is not counted as full: $out"

# a read that pi cut short (details.truncation) is no full read
CUT=$(read_in_full smith-git | node -e 'const b = JSON.parse(require("fs").readFileSync(0, "utf8")); b[1].message.details = { truncation: { truncated: true, truncatedBy: "lines" } }; console.log(JSON.stringify(b))')
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$(fields "$CUT" ui)") || fail "crashed on a truncated read"
[ "$(pi_field "$out" .result.block)" = true ] || fail "a truncated read must not load the skill: $out"

# a Serena write of a SKILL.md is governed in pi as it is in Claude Code, and its relative_path is read
out=$(pi_run "$EXTENSION" "$(event mcp__serena__replace_content '{"relative_path":"smith-x/SKILL.md","needle":"a","repl":"b","mode":"literal"}')" "$(fields "$EMPTY" ui)") || fail "crashed on a Serena write"
pi_expect "a Serena write of a SKILL.md needs smith-skills" "skill file write is governed by @smith-skills" "$(pi_field "$out" .result.reason)"
out=$(pi_run "$EXTENSION" "$(event mcp__serena__replace_content '{"relative_path":"notes/a.txt","needle":"a","repl":"b","mode":"literal"}')" "$(fields "$EMPTY" ui)") || fail "crashed on another Serena write"
pi_expect "a Serena write of another file is free" '"result":null' "$out"

# a /skill:name command that pi expanded loads the skill
SLASH='[{"type":"message","message":{"role":"user","content":"<skill name=\"smith-git\" location=\"/skills/smith-git/SKILL.md\">\nReferences are relative to /skills/smith-git.\n\nbody\n</skill>"}}]'
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$(fields "$SLASH" ui)") || fail "crashed with a skill command"
pi_expect "a skill command loads the skill" '"result":null' "$out"

# the skills a session always loads under another harness count for nothing here
ALWAYS=$(node -e 'console.log(JSON.parse(require("fs").readFileSync(process.argv[1], "utf8")).alwaysLoaded.length > 0)' "$ROOT/smith-guidance/skill-gate.json")
[ "$ALWAYS" = true ] || fail "the table lists the always-loaded skills of the other harness"
out=$(pi_run "$EXTENSION" "$(pi_bash_event 'git commit -m x')" "$(fields "$EMPTY" ui)") || fail "crashed on the always-loaded check"
pi_expect "no skill counts as loaded without a read" '"block":true' "$out"

# §ask: a command wrapped too deeply to scan
DEEP='git commit -m x'
for level in 1 2 3 4 5 6 7 8 9 10; do DEEP="sh -c \"$(printf '%s' "$DEEP" | sed 's/\\/\\\\/g; s/"/\\"/g')\""; done
out=$(pi_run "$EXTENSION" "$(pi_bash_event "$DEEP")" "$(fields "$EMPTY" ui)" true) || fail "crashed on a deep command"
[ "$(pi_field "$out" '.confirms.length')" = 1 ] || fail "one dialog is expected for a deep command: $out"
pi_expect "the dialog says it cannot scan" "this command is wrapped too deeply to scan" "$(pi_field "$out" '.confirms[0].message')"
out=$(pi_run "$EXTENSION" "$(pi_bash_event "$DEEP")" "$(fields "$EMPTY" noui)") || fail "crashed on a deep command without a UI"
[ "$(pi_field "$out" .result.block)" = true ] || fail "without a UI a deep command is blocked: $out"

# §spared
for command in 'ls -la' 'git status' 'gh pr view 5'; do
  out=$(pi_run "$EXTENSION" "$(pi_bash_event "$command")" "$(fields "$EMPTY" ui)") || fail "crashed on $command"
  pi_expect "no block for $command" '"result":null' "$out"
done
out=$(pi_run "$EXTENSION" "$(event read '{"path":"/x"}')" "$(fields "$EMPTY" ui)") || fail "crashed on read"
pi_expect "another tool runs" '"result":null' "$out"

# §fails-closed
out=$(node --input-type=module -e "
  import register from '$EXTENSION';
  const handlers = {};
  register({ on: (name, handler) => { handlers[name] = handler; }, getCommands: () => [] });
  const event = { toolName: 'bash', get input() { throw new Error('boom\nsecond line'); } };
  console.log(JSON.stringify(await handlers.tool_call(event, { cwd: '/', hasUI: false })));
") || fail "the extension crashed on a failing event"
pi_expect "a failure blocks" '"block":true' "$out"
pi_expect "the failure names the guard" "skill-load-gate: the guard failed" "$out"

# §independent
if grep -nE 'smith-ctx-claude|[.]claude|CLAUDE_(CONFIG|PROJECT)' "$EXTENSION" "$CORE" "$ROOT/smith-ctx-pi/scripts/lib/skills-loaded.mjs"  > /dev/null; then fail "the extension or the core names Claude Code"; fi

pi_loads "$EXTENSION"; status=$?
case "$status" in
  0) loaded="; pi loads it" ;;
  2) loaded="; pi is not installed, so the loader check was skipped" ;;
  *) fail "pi does not load the extension" ;;
esac
echo "PASS: pi skill-load-gate$loaded"
