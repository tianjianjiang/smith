#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
DIR="$HERE/../../references/checkpoint-state-integrity"
SCRIPT="$HERE/../write-checkpoint.sh"

failures=0
fail() { echo "FAIL: $1"; failures=$((failures + 1)); }

for doc in spec.md plan.md; do
  grep -q 'project_service.py:526' "$DIR/$doc" && fail "$doc cites project_service.py:526"
  grep -q 'not found in configuration' "$DIR/$doc" && fail "$doc names the move_project message"
  grep -q 'resolve_project_identifier' "$DIR/$doc" || fail "$doc does not name resolve_project_identifier"
done

grep -q 'read-note' "$DIR/plan.md" && fail "plan.md names read-note, which the script does not call"
grep -q 'read-note' "$SCRIPT" && fail "write-checkpoint.sh calls read-note; update plan.md"

grep -q 'write_to_basic_memory' "$DIR/spec.md" "$DIR/plan.md" && fail "a document names write_to_basic_memory"
grep -q 'write_and_verify_basic_memory()' "$SCRIPT" || fail "write-checkpoint.sh lacks write_and_verify_basic_memory"

if [ "$failures" = 0 ]; then echo "PASS: basic-memory-citations"; exit 0; fi
exit 1
