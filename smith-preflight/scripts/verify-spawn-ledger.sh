#!/bin/sh
# Print the subagent-contract verdict for the checkout the caller stands in.
# The guard's report script is the one of the sibling skill smith-ctx-claude,
# found from this script's own folder; without it, say so.
here="$(cd "$(dirname "$0")" && pwd -P)"
node "$here/../../smith-ctx-claude/scripts/spawn-ledger-report.mjs" 2>/dev/null \
  || echo "subagent-contract PROBE-UNAVAILABLE — no guard is installed next to this skill"
