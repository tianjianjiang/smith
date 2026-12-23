#!/bin/sh
# Print the review-converged verdict for the checkout the caller stands in.
# Arguments, such as --base «parent», pass through to review-receipt.mjs check.
HERE="$(cd "$(dirname "$0")" && pwd -P)"
exec node "$HERE/../../smith-review/scripts/review-receipt.mjs" check "$@"
