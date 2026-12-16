#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
EXTENSIONS="$ROOT/smith-ctx-pi/scripts"

fail() { echo "FAIL: $1"; exit 1; }

# Pi's own loader comes from the installed pi: follow the launcher on PATH to
# its agent folder and read the current version there. Nothing is written.
PI="$(command -v pi)" || { echo "SKIP: pi-loader (pi is not installed)"; exit 0; }
while [ -L "$PI" ]; do
  link="$(readlink "$PI")"
  case "$link" in /*) PI="$link" ;; *) PI="$(dirname "$PI")/$link" ;; esac
done
AGENT_DIR="$(dirname "$(dirname "$PI")")"
VERSION="$(head -n 1 "$AGENT_DIR/install/current-version" 2>/dev/null)"
PACKAGE="$AGENT_DIR/install/releases/$VERSION/node_modules/@earendil-works/pi-coding-agent/dist/index.js"
[ -n "$VERSION" ] && [ -f "$PACKAGE" ] || { echo "SKIP: pi-loader (no pi package found at $PACKAGE)"; exit 0; }

SCRATCH="$(mktemp -d)" || fail "mktemp"
count=0
for extension in "$EXTENSIONS"/*.mjs; do
  [ -f "$extension" ] || continue
  count=$((count + 1))
  out=$(node --input-type=module -e "
    import { discoverAndLoadExtensions } from '$PACKAGE';
    const result = await discoverAndLoadExtensions([process.argv[1]], process.argv[2], process.argv[2] + '/agent');
    console.log(JSON.stringify({
      errors: result.errors,
      handlers: result.extensions.flatMap((loaded) => [...loaded.handlers.keys()]),
    }));
  " "$extension" "$SCRATCH" 2>&1) || fail "pi's loader crashed on $extension: $out"
  printf '%s' "$out" | grep -qF '"errors":[]' || fail "pi did not load $extension: $out"
  printf '%s' "$out" | grep -qF '"tool_call"' || fail "$extension registered no tool_call handler: $out"
done
[ "$count" -gt 0 ] || fail "no extension found under $EXTENSIONS"

echo "PASS: pi loads every extension ($count)"
