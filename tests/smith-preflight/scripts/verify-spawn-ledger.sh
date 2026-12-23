#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
. "$HERE/../../../tools/test/helpers/skill-line.sh"
. "$HERE/../../../tools/test/helpers/skill-links.sh"
ROOT="$(cd "$HERE/../../.." && pwd)"
PREFLIGHT="$ROOT/smith-preflight/SKILL.md"
PROBE_MARK='smith-preflight/scripts/verify-spawn-ledger.sh'
LINE_MARK="\${CLAUDE_SKILL_DIR}/${PROBE_MARK#smith-preflight/}"
LIB="$ROOT/smith-ctx-claude/scripts/lib/spawn-ledger.mjs"
UNAVAILABLE='subagent-contract PROBE-UNAVAILABLE — no guard is installed next to this skill'

fail() { echo "FAIL: verify-spawn-ledger: $1"; exit 1; }

# A caller inside a git hook or worktree command must not steer the fixture git calls.
unset GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR GIT_INDEX_FILE

[ -r "$PREFLIGHT" ] || fail "cannot read smith-preflight/SKILL.md"
case "$(grep -F -- "$LINE_MARK" "$PREFLIGHT" | grep -c -F -- '!`')" in
  0) fail "smith-preflight/SKILL.md no longer runs $PROBE_MARK" ;;
  1) ;;
  *) fail "smith-preflight/SKILL.md runs $PROBE_MARK on more than one line" ;;
esac
probe="$(grep -F -- "$LINE_MARK" "$PREFLIGHT" | grep -F -- '!`' | sed -n 's/^.*!`\(.*\)`$/\1/p')"
[ -n "$probe" ] \
  || fail "the $PROBE_MARK line is not a !\`command\` live-state probe"

GRANT="Bash(sh *$PROBE_MARK*)"
grep -m 1 '^allowed-tools:' "$PREFLIGHT" | grep -q -F -- "$GRANT" \
  || fail "the allowed-tools line of smith-preflight/SKILL.md does not grant $GRANT, so the probe cannot run in the normal permission mode"

TMPD="$(scratch_folder)" && [ -d "$TMPD" ] || fail "mktemp could not create a fixture folder"
# One folder of skills, as a checkout or a plugin copy holds them, and one with the guard's skill missing.
mkdir -p "$TMPD/skills" "$TMPD/bare" "$TMPD/config" || fail "could not create the fixture folders"
for skill in smith-preflight smith-ctx-claude; do
  cp -R "$ROOT/$skill" "$TMPD/skills/" || fail "could not copy $skill into the fixture"
done
cp -R "$ROOT/smith-preflight" "$TMPD/bare/" || fail "could not copy smith-preflight into the no-guard fixture"
make_skill_links "$TMPD/linked" "$ROOT" smith-preflight smith-ctx-claude || fail "could not link the skill folders"

REPO="$TMPD/repo"
git init -q -b feature "$REPO" || fail "could not create the fixture repository"
git -C "$REPO" -c user.name=t -c user.email=t@example.com -c commit.gpgsign=false \
  commit -q --allow-empty -m base || fail "could not commit in the fixture repository"

ledger_path() { # «config dir»
  (cd "$REPO" && CLAUDE_CONFIG_DIR="$1" node -e '
import(process.argv[1]).then(m => process.stdout.write(m.ledgerPath(m.scopeRootFor(process.argv[2]))));' "$LIB" "$REPO")
}
LEDGER="$(ledger_path "$TMPD/config")"
[ -n "$LEDGER" ] || fail "could not derive the ledger path"
mkdir -p "$TMPD/config/plans" || fail "could not create the plans folder"

entry() { # «verdict» «extra json»
  line="$(printf '{"ts":"2026-08-27T12:00:00.000Z","session":"s","branch":"feature","tool":"Agent","subagent_type":"general-purpose","verdict":"%s"%s}' "$1" "$2")"
  printf '%s\n' "$line" >> "$LEDGER" || fail "could not write a ledger entry"
}

expect() { # «expected prefix» «case» «skill folder»
  new="$(cd "$REPO" && export CLAUDE_CONFIG_DIR="$TMPD/config" && run_skill_line "$probe" "$3")"
  case "$new" in
    "$1"*) ;;
    *) fail "with $2, the probe in smith-preflight/SKILL.md printed '$new', expected '$1…'" ;;
  esac
}

expect "subagent-contract SKIP:no-ledger" "no ledger" "$TMPD/skills/smith-preflight"
entry contract-pasted ""
entry exempt ""
expect "subagent-contract PASS" "a ledger that passes" "$TMPD/skills/smith-preflight"
expect "subagent-contract PASS" "a ledger that passes, reached through a link" "$TMPD/linked/skills/preflight"
entry unenforced ',"reason":"opt-out"'
expect "subagent-contract FAIL:unchecked-spawn(opt-out)" "a ledger that fails" "$TMPD/skills/smith-preflight"
expect "$UNAVAILABLE" "no guard installed" "$TMPD/bare/smith-preflight"

echo "PASS: verify-spawn-ledger"
