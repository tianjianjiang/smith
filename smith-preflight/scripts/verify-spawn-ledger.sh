#!/bin/sh
# Print the subagent-contract verdict for the checkout the caller stands in.
# The guard's report script is found through the configuration folder, with
# the $HOME/.claude fallback; without a guard there, say so.
config_dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
node "$config_dir/skills/smith-ctx-claude/scripts/spawn-ledger-report.mjs" 2>/dev/null \
  || echo "subagent-contract PROBE-UNAVAILABLE — this profile has no guard installed at its skills path"
