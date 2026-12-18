#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
ROOT="$(cd "$HERE/../../.." && pwd)"
PREFLIGHT="$ROOT/smith-preflight/SKILL.md"
PROBE_MARK='smith-preflight/scripts/verify-spawn-ledger.sh'
LIB="$ROOT/smith-ctx-claude/scripts/lib/spawn-ledger.mjs"
UNAVAILABLE='subagent-contract PROBE-UNAVAILABLE — this profile has no guard installed at its skills path'

fail() { echo "FAIL: verify-spawn-ledger: $1"; exit 1; }

# A caller inside a git hook or worktree command must not steer the fixture git calls.
unset GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR GIT_INDEX_FILE

[ -r "$PREFLIGHT" ] || fail "cannot read smith-preflight/SKILL.md"
case "$(grep -F -- "$PROBE_MARK" "$PREFLIGHT" | grep -c -F -- '!`')" in
  0) fail "smith-preflight/SKILL.md no longer runs $PROBE_MARK" ;;
  1) ;;
  *) fail "smith-preflight/SKILL.md runs $PROBE_MARK on more than one line" ;;
esac
probe="$(grep -F -- "$PROBE_MARK" "$PREFLIGHT" | grep -F -- '!`' | sed -n 's/^.*!`\(.*\)`$/\1/p')"
[ -n "$probe" ] \
  || fail "the $PROBE_MARK line is not a !\`command\` live-state probe"

GRANT="Bash(sh *$PROBE_MARK*)"
grep -m 1 '^allowed-tools:' "$PREFLIGHT" | grep -q -F -- "$GRANT" \
  || fail "the allowed-tools line of smith-preflight/SKILL.md does not grant $GRANT, so the probe cannot run in the normal permission mode"

# The line that smith-preflight/SKILL.md ran before the script took its place.
OLD_PROBE='node -e '"'"'const configDir=process.env.CLAUDE_CONFIG_DIR||process.env.HOME+"/.claude";import(configDir+"/skills/smith-ctx-claude/scripts/spawn-ledger-report.mjs").catch(()=>{process.exitCode=1})'"'"' 2>/dev/null || echo "subagent-contract PROBE-UNAVAILABLE — this profile has no guard installed at its skills path"'

TMPD="$(scratch_folder)" && [ -d "$TMPD" ] || fail "mktemp could not create a fixture folder"
mkdir -p "$TMPD/config/skills" "$TMPD/home/.claude/skills" "$TMPD/bare/skills" "$TMPD/bare-home/.claude/skills" \
  || fail "could not create the fixture folders"
for skill in smith-preflight smith-ctx-claude; do
  cp -R "$ROOT/$skill" "$TMPD/config/skills/" || fail "could not copy $skill into the CLAUDE_CONFIG_DIR fixture"
  cp -R "$ROOT/$skill" "$TMPD/home/.claude/skills/" || fail "could not copy $skill into the HOME fixture"
done
cp -R "$ROOT/smith-preflight" "$TMPD/bare/skills/" || fail "could not copy smith-preflight into the no-guard fixture"
cp -R "$ROOT/smith-preflight" "$TMPD/bare-home/.claude/skills/" || fail "could not copy smith-preflight into the no-guard HOME fixture"

REPO="$TMPD/repo"
git init -q -b feature "$REPO" || fail "could not create the fixture repository"
git -C "$REPO" -c user.name=t -c user.email=t@example.com -c commit.gpgsign=false \
  commit -q --allow-empty -m base || fail "could not commit in the fixture repository"

ledger_path() { # «config dir»
  (cd "$REPO" && CLAUDE_CONFIG_DIR="$1" node -e '
import(process.argv[1]).then(m => process.stdout.write(m.ledgerPath(m.scopeRootFor(process.argv[2]))));' "$LIB" "$REPO")
}
CFG_LEDGER="$(ledger_path "$TMPD/config")"
HOME_LEDGER="$(ledger_path "$TMPD/home/.claude")"
[ -n "$CFG_LEDGER" ] && [ -n "$HOME_LEDGER" ] || fail "could not derive the ledger paths"
mkdir -p "$TMPD/config/plans" "$TMPD/home/.claude/plans" || fail "could not create the plans folders"

entry() { # «verdict» «extra json»
  line="$(printf '{"ts":"2026-08-27T12:00:00.000Z","session":"s","branch":"feature","tool":"Agent","subagent_type":"general-purpose","verdict":"%s"%s}' "$1" "$2")"
  printf '%s\n' "$line" >> "$CFG_LEDGER" && printf '%s\n' "$line" >> "$HOME_LEDGER" \
    || fail "could not write a ledger entry"
}

run() { # «command» «config» «home» — config "-" leaves CLAUDE_CONFIG_DIR unset
  if [ "$2" = - ]; then
    (cd "$REPO" && unset CLAUDE_CONFIG_DIR && HOME="$3" sh -c "$1")
  else
    (cd "$REPO" && HOME="$3" CLAUDE_CONFIG_DIR="$2" sh -c "$1")
  fi
}

expect() { # «expected prefix» «case» «config» «home» «label»
  new="$(run "$probe" "$3" "$4")"
  old="$(run "$OLD_PROBE" "$3" "$4")"
  case "$new" in
    "$1"*) ;;
    *) fail "with $2 and $5, the probe in smith-preflight/SKILL.md printed '$new', expected '$1…'" ;;
  esac
  [ "$old" = "$new" ] \
    || fail "with $2 and $5, the former line printed '$old' and the line of the skill printed '$new'"
}
expect_both() {
  expect "$1" "$2" "$TMPD/config" "$TMPD/empty-home" "CLAUDE_CONFIG_DIR set"
  expect "$1" "$2" - "$TMPD/home" "CLAUDE_CONFIG_DIR unset"
}

expect_both "subagent-contract SKIP:no-ledger" "no ledger"
entry contract-pasted ""
entry exempt ""
expect_both "subagent-contract PASS" "a ledger that passes"
entry unenforced ',"reason":"opt-out"'
expect_both "subagent-contract FAIL:unchecked-spawn(opt-out)" "a ledger that fails"
expect "$UNAVAILABLE" "no guard installed" "$TMPD/bare" "$TMPD/empty-home" "CLAUDE_CONFIG_DIR set"
expect "$UNAVAILABLE" "no guard installed" - "$TMPD/bare-home" "CLAUDE_CONFIG_DIR unset"

echo "PASS: verify-spawn-ledger"
