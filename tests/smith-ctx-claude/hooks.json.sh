#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../tools/test/helpers/scratch.sh"
ROOT="$(cd "$HERE/../.." && pwd)"
HOOKS="$ROOT/smith-ctx-claude/hooks.json"
PLUGIN="$ROOT/.claude-plugin/plugin.json"
MARKETPLACE="$ROOT/.claude-plugin/marketplace.json"
REFERENCE="$ROOT/smith-ctx-claude/references/HOOKS.md"
FIXTURE="$ROOT/tools/test/fixtures/smith-ctx-claude/hooks.json/settings.json"
fail() { echo "FAIL: $1"; exit 1; }
command -v jq > /dev/null 2>&1 || fail "jq is not on PATH"
for file in "$HOOKS" "$PLUGIN" "$MARKETPLACE"; do
  [ -f "$file" ] || fail "${file#"$ROOT"/} does not exist"
done
jq -e '.hooks | type == "object"' "$HOOKS" > /dev/null || fail "hooks.json is not a hooks object"

# Lists the command of every handler of a hooks file, one per line.
commands_of() { jq -r '.hooks[][].hooks[].command' "$1"; }

# The script paths of a hooks file, relative to the plugin root.
scripts_of() {
  commands_of "$1" | grep -o '\${CLAUDE_PLUGIN_ROOT}/[A-Za-z0-9_./-]*' | sed 's|^\${CLAUDE_PLUGIN_ROOT}/||' | sort -u
}

# Prints each entry of a hooks file that names a script the repository lacks.
missing_scripts() {
  scripts_of "$1" | while IFS= read -r script; do
    [ -f "$ROOT/$script" ] || echo "$script"
  done
}

# §owner-rows: the registry and the overview of each owner agree both ways
OWNERS="smith-ctx-claude smith-git smith-standards smith-serena"
overview_scripts() {
  awk '/^## Overview$/ { on = 1; next } /^## / { on = 0 } on' "$ROOT/$1/references/HOOKS.md" 2> /dev/null | grep '^| `' | sed 's/^| `\([^` ]*\).*/\1/' | sort -u
}
# Prints each script of the hooks file $1 that has no row in the overview of its owner, the first folder of its path.
scripts_without_row() {
  scripts_of "$1" | while IFS= read -r script; do
    overview_scripts "${script%%/*}" | grep -q -x -F -e "${script##*/}" || echo "$script"
  done
}
# Prints each script named in an overview row of an owner that the hooks file $1 does not register under that owner.
rows_without_script() {
  registered="$(scripts_of "$1")"
  for owner in $OWNERS; do
    for name in $(overview_scripts "$owner"); do
      printf '%s\n' "$registered" | grep -q -e "^$owner/.*/$name\$" || echo "$owner/$name"
    done
  done
}
missing="$(scripts_without_row "$HOOKS")"
[ -z "$missing" ] || fail "hooks.json registers scripts that have no row in the overview of their owner: $missing"
missing="$(rows_without_script "$HOOKS")"
[ -z "$missing" ] || fail "an overview row names a script that hooks.json does not register: $missing"
overview_scripts smith-ctx-claude | grep -q -x -F 'skill-lint.mjs' || fail "the row with arguments (skill-lint.mjs --hook) was not read"
SCRATCH="$(scratch_folder)" || fail "mktemp"
jq '.hooks.Stop[0].hooks += [{"type":"command","command":"node \"${CLAUDE_PLUGIN_ROOT}/smith-ctx-claude/scripts/no-row-script.mjs\""}]' "$HOOKS" > "$SCRATCH/no-row.json"
[ "$(scripts_without_row "$SCRATCH/no-row.json")" = "smith-ctx-claude/scripts/no-row-script.mjs" ] || fail "a registered script without a row must be named, got: $(scripts_without_row "$SCRATCH/no-row.json")"
jq 'del(.hooks.PostToolUse[] | select(.hooks[0].command | contains("skill-lint.mjs")))' "$HOOKS" > "$SCRATCH/without-lint.json"
[ "$(rows_without_script "$SCRATCH/without-lint.json")" = "smith-ctx-claude/skill-lint.mjs" ] || fail "a row whose handler is removed must be named, got: $(rows_without_script "$SCRATCH/without-lint.json")"

# §plugin-root
bad="$(commands_of "$HOOKS" | grep -v '"\${CLAUDE_PLUGIN_ROOT}/' || true)"
[ -z "$bad" ] || fail "a command does not name its script through \"\${CLAUDE_PLUGIN_ROOT}/: $bad"
bad="$(commands_of "$HOOKS" | grep -e '\$HOME' -e '~' -e ' /' || true)"
[ -z "$bad" ] || fail "a command names a home folder or an absolute path: $bad"
bad="$(commands_of "$HOOKS" | sed 's|"\${CLAUDE_PLUGIN_ROOT}/[^"]*"||g' | grep 'CLAUDE_PLUGIN_ROOT' || true)"
[ -z "$bad" ] || fail "a \${CLAUDE_PLUGIN_ROOT} is not inside double quotes: $bad"

# §scripts-exist
missing="$(missing_scripts "$HOOKS")"
[ -z "$missing" ] || fail "hooks.json names scripts the repository lacks: $missing"
commands_of "$HOOKS" | grep '^"\${CLAUDE_PLUGIN_ROOT}/[^"]*"$' | sed 's|^"\${CLAUDE_PLUGIN_ROOT}/||; s|"$||' | while IFS= read -r script; do
  [ -x "$ROOT/$script" ] || { echo "FAIL: $script runs directly and is not executable"; exit 1; }
done || exit 1

# §retired-entry
SCRATCH="$(scratch_folder)" || fail "mktemp"
jq '.hooks.Stop[0].hooks += [{"type":"command","command":"node \"${CLAUDE_PLUGIN_ROOT}/smith-ctx-claude/scripts/retired-script.mjs\""}]' "$HOOKS" > "$SCRATCH/retired.json"
missing="$(missing_scripts "$SCRATCH/retired.json")"
[ "$missing" = "smith-ctx-claude/scripts/retired-script.mjs" ] || fail "an entry for a retired script must be named, got: $missing"

# §no-repeat
repeated="$(jq -r '.hooks | to_entries[] | .key as $event | .value[] | (.matcher // "") as $matcher | .hooks[] | "\($event)|\($matcher)|\(.command)"' "$HOOKS" | sort | uniq -d)"
[ -z "$repeated" ] || fail "a handler is registered twice: $repeated"

# §manifest
[ "$(jq -r '.hooks' "$PLUGIN")" = "./smith-ctx-claude/hooks.json" ] || fail "plugin.json must name ./smith-ctx-claude/hooks.json as hooks"
[ "$(jq 'has("version")' "$PLUGIN")" = false ] || fail "plugin.json must carry no version"
# the plugin's name, its marketplace entry and its skills are checked in tests/.claude-plugin/plugin.json.sh

# §registration-steps: the switch of a profile, in order, with no install of the earlier name
section_lines="$(awk '/^## Registration$/ { on = 1; next } /^## / { on = 0 } on { print NR ": " $0 }' "$REFERENCE")"
line_of() { printf '%s\n' "$section_lines" | grep -F -- "$1" | head -1 | cut -d: -f1; }
check="$(line_of 'claude plugin details smith@smith')"
trash="$(line_of '/usr/bin/trash')"
[ -n "$check" ] && [ -n "$trash" ] || fail "Registration must give the check of the plugin's skills and the move of the skills link to the Trash"
[ "$check" -lt "$trash" ] || fail "Registration must give the check of the plugin's skills before the removal of the skills link"
printf '%s\n' "$section_lines" | grep -q 'claude plugin install smith-hooks' && fail "Registration must not install smith-hooks"
printf '%s\n' "$section_lines" | grep -q -F 'renames' || fail "Registration must say that the map renames makes an install unnecessary"
printf '%s\n' "$section_lines" | grep -q -F 'excluded from git' || fail "Registration must say that a skill kept on one machine needs its own link, excluded from git"
grep -q 'ln -sf \$HOME/\.smith \$HOME/\.claude/skills' "$ROOT/smith-ctx-claude/REFERENCE.md" && fail "REFERENCE.md must give no line that links the checkout as the skills folder"

# §timeout-seconds: Claude Code counts `timeout` in seconds and runs a command
# handler for 600 seconds when none is given
over="$(jq -r '.hooks | to_entries[] | .key as $event | .value[].hooks[] | select(has("timeout")) | select((.timeout | type != "number") or .timeout < 1 or .timeout > 600) | "\($event): \(.timeout) \(.command)"' "$HOOKS")"
[ -z "$over" ] || fail "a timeout is not between 1 and 600 seconds: $over"

without="$(jq -r '.hooks.SessionStart[] | select(.matcher == "compact") | .hooks[] | select(has("timeout") | not) | .command' "$HOOKS")"
[ -z "$without" ] || fail "a handler of the compact group has no timeout, as the others of its block have: $without"

# §memories-link
[ "$(jq '[.hooks.SessionStart[].hooks[].command | select(contains("smith-serena/scripts/link-worktree-memories.sh"))] | length' "$HOOKS")" -ge 1 ] || fail "SessionStart must run link-worktree-memories.sh"

# §cleanup: the filter is the one the reference shows
FILTER_FILE="$SCRATCH/filter.jq"
awk '/^### Remove earlier entries$/ { in_section = 1 } in_section && /^```jq$/ { on = 1; next } on && /^```$/ { exit } on' "$REFERENCE" > "$FILTER_FILE"
[ -s "$FILTER_FILE" ] || fail "HOOKS.md holds no cleanup filter under "Remove earlier entries""
jq -f "$FILTER_FILE" "$FIXTURE" > "$SCRATCH/cleaned.json" || fail "the cleanup filter fails on the fixture"
[ "$(jq -r '.theme' "$SCRATCH/cleaned.json")" = dark ] || fail "the cleanup must keep a key outside hooks"
[ "$(jq '[.hooks[][].hooks[].command | select(test("(^|[/ \"\\u0027])smith-[a-z-]+/scripts/"))] | length' "$SCRATCH/cleaned.json")" = 0 ] || fail "the cleanup must remove every smith handler"
[ "$(jq -r '.hooks.PreToolUse[0].hooks[0].command' "$SCRATCH/cleaned.json")" = "other-tool hook claude" ] || fail "the cleanup must keep another tool's handler in the same group"
[ "$(jq -r '.hooks.Notification[0].hooks[0].command' "$SCRATCH/cleaned.json")" = "notify-tool" ] || fail "the cleanup must keep an unrelated event"
[ "$(jq -r '.hooks.Notification[0].hooks[1].command' "$SCRATCH/cleaned.json")" = "node /opt/acme-smith-helper/scripts/notify.mjs" ] || fail "the cleanup must keep a handler whose path only contains a smith folder name inside another name"
[ "$(jq '[.hooks[][] | select(.hooks | length == 0)] | length' "$SCRATCH/cleaned.json")" = 0 ] || fail "the cleanup must leave no empty group"
[ "$(jq '.hooks | has("Stop")' "$SCRATCH/cleaned.json")" = false ] || fail "the cleanup must drop an event whose groups are all gone"

# §valid
if command -v claude > /dev/null 2>&1; then
  handlers="$(commands_of "$HOOKS" | wc -l | tr -d ' ')"
  report="$(cd "$ROOT" && claude plugin validate . 2>&1)" || fail "claude plugin validate failed: $report"
  listed="$(printf '%s\n' "$report" | grep -c '^  ❯ hooks:')"
  [ "$listed" = "$handlers" ] || fail "claude plugin validate lists $listed hooks, hooks.json has $handlers"
else
  echo "SKIP: claude plugin validate (no claude on PATH)"
fi

# §independent
if grep -l -e 'hooks.json' -e '.claude-plugin' -e 'CLAUDE_PLUGIN_ROOT' "$ROOT"/smith-ctx-pi/scripts/*.mjs "$ROOT/package.json" 2> /dev/null | grep -q .; then
  fail "a pi extension or package.json names a file of the Claude Code registration"
fi

echo "PASS: hooks.json"
