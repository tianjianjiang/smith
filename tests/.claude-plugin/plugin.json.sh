#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../tools/test/helpers/scratch.sh"
ROOT="$(cd "$HERE/../.." && pwd)"
PLUGIN="$ROOT/.claude-plugin/plugin.json"
MARKETPLACE="$ROOT/.claude-plugin/marketplace.json"
fail() { echo "FAIL: plugin.json: $1"; exit 1; }
command -v jq > /dev/null 2>&1 || fail "jq is not on PATH"

# §plugin-manifest
[ "$(jq -r '.name' "$PLUGIN")" = "smith" ] || fail "plugin.json must name the plugin smith"
[ "$(jq -r '.hooks' "$PLUGIN")" = "./smith-ctx-claude/hooks.json" ] || fail "plugin.json must name ./smith-ctx-claude/hooks.json as hooks"
[ "$(jq 'has("version")' "$PLUGIN")" = false ] || fail "plugin.json must carry no version"
[ "$(jq 'has("skills")' "$PLUGIN")" = false ] || fail "plugin.json must carry no skills key: skills/ is the default folder"
[ "$(jq -r '.name' "$MARKETPLACE")" = "smith" ] || fail "marketplace.json must be named smith"
[ "$(jq -r '.plugins[] | select(.name == "smith") | .source' "$MARKETPLACE")" = "./" ] || fail "marketplace.json must list smith with the source ./"
[ "$(jq -c '.renames' "$MARKETPLACE")" = '{"smith-hooks":"smith"}' ] || fail "marketplace.json must carry the map renames from smith-hooks to smith"

# §instructions-from-install
[ "$(jq -c 'keys | sort' "$PLUGIN")" = '["description","hooks","name","repository"]' ] || fail "plugin.json has a key besides name, description, repository and hooks"

# §skill-links
tracked_skills="$(git -C "$ROOT" ls-files 'smith-*/SKILL.md' | sed 's|/SKILL.md$||; s|^smith-||' | sort)"
tracked_links="$(git -C "$ROOT" ls-files -s skills | awk '$1 == "120000" { sub(/^skills\//, "", $4); print $4 }' | sort)"
[ -n "$tracked_skills" ] || fail "no tracked smith-*/SKILL.md"
[ "$(git -C "$ROOT" ls-files skills | wc -l | tr -d ' ')" = "$(printf '%s\n' "$tracked_links" | wc -l | tr -d ' ')" ] \
  || fail "skills/ holds an entry that is not a link"
missing="$(printf '%s\n' "$tracked_skills" | while IFS= read -r name; do printf '%s\n' "$tracked_links" | grep -q -x -F -- "$name" || echo "$name"; done)"
[ -z "$missing" ] || fail "no tracked link in skills/ for: $missing"
extra="$(printf '%s\n' "$tracked_links" | while IFS= read -r name; do printf '%s\n' "$tracked_skills" | grep -q -x -F -- "$name" || echo "$name"; done)"
[ -z "$extra" ] || fail "a tracked link in skills/ without a skill folder: $extra"
printf '%s\n' "$tracked_skills" | while IFS= read -r name; do
  [ "$(readlink "$ROOT/skills/$name")" = "../smith-$name" ] || { echo "FAIL: plugin.json: skills/$name must link to ../smith-$name, it links to $(readlink "$ROOT/skills/$name")"; exit 1; }
  [ "$(sed -n 's/^name: //p' "$ROOT/smith-$name/SKILL.md" | head -1)" = "smith-$name" ] || { echo "FAIL: plugin.json: the name in smith-$name/SKILL.md is not smith-$name"; exit 1; }
done || exit 1

# §plugin-skill-count
if command -v claude > /dev/null 2>&1; then
  TMPD="$(scratch_folder)" && [ -d "$TMPD" ] || fail "mktemp could not create a fixture folder"
  mkdir "$TMPD/copy" "$TMPD/config" || fail "could not create the fixture folders"
  # the tracked files as the worktree holds them: a copy of the index, refreshed from the worktree, leaves the real index alone
  cp "$(git -C "$ROOT" rev-parse --path-format=absolute --git-path index)" "$TMPD/index" || fail "could not copy the index"
  GIT_INDEX_FILE="$TMPD/index" git -C "$ROOT" add -u || fail "could not refresh the copied index"
  git -C "$ROOT" archive --format=tar "$(GIT_INDEX_FILE="$TMPD/index" git -C "$ROOT" write-tree)" | tar -x -C "$TMPD/copy" || fail "could not copy the tracked files"
  count="$(printf '%s\n' "$tracked_skills" | wc -l | tr -d ' ')"
  details="$(CLAUDE_CONFIG_DIR="$TMPD/config" claude plugin marketplace add "$TMPD/copy" > /dev/null 2>&1 \
    && CLAUDE_CONFIG_DIR="$TMPD/config" claude plugin install smith@smith > /dev/null 2>&1 \
    && CLAUDE_CONFIG_DIR="$TMPD/config" claude plugin details smith 2>&1)" || fail "claude could not install the copy in a scratch profile"
  printf '%s\n' "$details" | grep -q -E "Skills \($count\)" || fail "claude plugin details does not list $count skills: $(printf '%s\n' "$details" | grep 'Skills (')"
  hooks_expected="$(jq -r '.hooks | keys | length' "$ROOT/smith-ctx-claude/hooks.json")"
  printf '%s\n' "$details" | grep -q -E "Hooks \($hooks_expected\)" || fail "claude plugin details does not list $hooks_expected hook events"
else
  echo "SKIP: plugin.json: claude is not on PATH, the install check did not run"
fi

echo "PASS: plugin.json"
