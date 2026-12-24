#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../../tools/test/helpers/scratch.sh"
ROOT="$(cd "$HERE/../../../.." && pwd)"
. "$ROOT/tools/test/helpers/pi-loader.sh"
EXTENSION="$ROOT/smith-ctx-pi/scripts/erase-guard.mjs"
fail() { echo "FAIL: $1"; exit 1; }

# an installed pi that resolves loads the extension, and this case is passed over when there is none
if command -v pi > /dev/null 2>&1; then
  out=$(pi_loads "$EXTENSION"); status=$?
  [ "$status" = 0 ] || fail "pi on PATH must load the extension, got status $status: $out"
fi

# a pi on PATH whose package cannot be found is a failure, never a skip
SCRATCH="$(scratch_folder)" || fail "mktemp"
mkdir "$SCRATCH/bin"
printf '#!/bin/sh\nexit 0\n' > "$SCRATCH/bin/pi"
chmod +x "$SCRATCH/bin/pi"
out=$(PATH="$SCRATCH/bin:$PATH"; pi_loads "$EXTENSION"); status=$?
[ "$status" = 1 ] || fail "an unresolvable pi must fail with status 1, got $status: $out"
printf '%s' "$out" | grep -qF "pi is installed at $SCRATCH/bin/pi but its package was not found: layout not supported" || fail "the failure must name the launcher and say the layout is not supported: $out"

NPM="$SCRATCH/npm/node_modules"
PACKAGE="$NPM/@earendil-works/pi-coding-agent"
mkdir -p "$PACKAGE/dist/bundle" "$NPM/.bin"
: > "$PACKAGE/dist/index.js"
printf '#!/bin/sh\nexit 0\n' > "$PACKAGE/dist/bundle/cli.js"
chmod +x "$PACKAGE/dist/bundle/cli.js"
ln -s ../@earendil-works/pi-coding-agent/dist/bundle/cli.js "$NPM/.bin/pi"
out=$(PATH="$NPM/.bin:$PATH"; pi_find_package); status=$?
[ "$status" = 0 ] || fail "a plain npm install must be found, got status $status: $out"
[ "$out" -ef "$PACKAGE/dist/index.js" ] || fail "a plain npm install resolves to its dist/index.js, got: $out"

# no pi on PATH skips: a PATH holding node and the basic tools but no pi
NODE_DIR="$(dirname "$(command -v node)")"
out=$(PATH="$NODE_DIR:/usr/bin:/bin"; if command -v pi > /dev/null 2>&1; then echo "pi still on PATH"; exit 9; fi; pi_loads "$EXTENSION"); status=$?
case "$out" in "pi still on PATH") echo "SKIP: no-pi case (pi sits beside node or in /usr/bin)" ;; *) [ "$status" = 2 ] || fail "no pi on PATH must skip with status 2, got $status: $out" ;; esac

echo "PASS: pi-loader"
