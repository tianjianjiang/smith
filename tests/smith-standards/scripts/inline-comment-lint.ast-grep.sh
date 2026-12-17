#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
RULES="$HERE/../../../smith-standards/scripts/inline-comment-lint.ast-grep.yml"

fail() { echo "FAIL: $1"; exit 1; }
if command -v ast-grep >/dev/null 2>&1; then
  SG=ast-grep
elif command -v sg >/dev/null 2>&1 && sg --version 2>/dev/null | grep -q ast-grep; then
  SG=sg
elif command -v npx >/dev/null 2>&1; then
  SG="npx -y -p @ast-grep/cli@0.51.0 ast-grep"
else
  fail "neither ast-grep nor npx is installed"
fi

DIR="$(scratch_folder)" || fail "no temp folder"

flagged() { $SG scan -r "$RULES" --json=compact "$DIR/$1" 2>/dev/null | grep -o '"ruleId"' | wc -l | tr -d ' '; }
expect() {
  got=$(flagged "$2")
  [ "$got" = "$3" ] || fail "$1: expected $3 flagged comments, got $got"
}

printf 'const a = 1; // trailing note\n// own-line note\n/* block note */\n// TODO: later\nconsole.log(a);\n' > "$DIR/with.js"
printf 'const a = 1;\nconsole.log(a);\n' > "$DIR/without.js"
printf '#!/usr/bin/env node\n// eslint-disable-next-line no-console\nconsole.log(1);\n' > "$DIR/directive.js"
printf '#!/usr/bin/env python3\n# own-line note\nx = 1  # trailing note\n# TODO: later\n# print(x)\ny = 2  # noqa: E501\nz = 3  # type: ignore\n' > "$DIR/with.py"
printf 'x = 1\n' > "$DIR/without.py"
printf '#!/bin/sh\n# own-line note\necho hi # trailing\n# shellcheck disable=SC2034\nv=1\n' > "$DIR/with.sh"
printf '#!/bin/sh\necho hi\n' > "$DIR/without.sh"
printf '# own-line\nkey: 1 # trailing\n' > "$DIR/with.yaml"
printf 'key: 1\n' > "$DIR/without.yaml"

expect "js comments flagged" with.js 4
expect "js without comments" without.js 0
expect "js shebang and eslint directive allowed" directive.js 0
expect "python comments flagged, shebang and pragmas allowed" with.py 4
expect "python without comments" without.py 0
expect "shell comments flagged, shebang and shellcheck allowed" with.sh 2
expect "shell without comments" without.sh 0
expect "yaml comments flagged" with.yaml 2
expect "yaml without comments" without.yaml 0

echo "PASS: inline-comment-lint.ast-grep"
