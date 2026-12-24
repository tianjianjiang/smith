#!/bin/sh
# A typed command counts as ship or review only when the whole name was typed.
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../../tools/test/helpers/scratch.sh"
MODULE="$HERE/../../../../smith-ctx-claude/scripts/lib/typed-ship-or-review.mjs"
TMPD="$(scratch_folder)"
fail() { echo "FAIL: typed-ship-or-review: $1"; exit 1; }

# $1 is the text of a human turn, as JSON
verdict() {
  printf '{"type":"user","origin":{"kind":"human"},"message":{"content":%s}}\n' "$1" > "$TMPD/t.jsonl"
  node --input-type=module -e "
    import { invokedShipOrReview } from \"$MODULE\";
    console.log(invokedShipOrReview(process.argv[1]));
  " "$TMPD/t.jsonl"
}
expect() { # «expected» «JSON text» «label»
  got="$(verdict "$2")" || fail "$3: the module crashed"
  [ "$got" = "$1" ] || fail "$3: expected $1, got $got"
}

for text in '"/smith-ship"' '"/smith-ship now"' '"/smith:ship"' '"/smith:smith-ship"' '"/smith:ship\nnow"' \
  '"/smith-review"' '"/smith-review now"' '"/smith:review"' '"/smith:smith-review"' '"/smith:review\nnow"' \
  '"<command-name>/smith:ship</command-name>"' '"<command-name>/smith-review</command-name>"'; do
  expect true "$text" "typed $text"
done
for text in '"/smith-shipping"' '"/smith-review-claude"' '"/smith:ship-x"' '"/smith:review-claude"' '"/other:ship"' \
  '"/other:smith-ship"' '"please run /smith:ship"' '"/smith:"'; do
  expect false "$text" "typed $text"
done
# the same event without a human origin counts for none of them
printf '{"type":"user","message":{"content":"/smith:ship"}}\n' > "$TMPD/n.jsonl"
[ "$(node --input-type=module -e "import { invokedShipOrReview } from \"$MODULE\"; console.log(invokedShipOrReview(process.argv[1]));" "$TMPD/n.jsonl")" = false ] || fail "a turn without a human origin must not count"

echo "PASS: typed-ship-or-review"
