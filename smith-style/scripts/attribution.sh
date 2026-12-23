#!/usr/bin/env bash

SCRIPTS_DIR="$(cd "$(dirname "$0")" && pwd -P)"
SMITH_ROOT="$(dirname "$(dirname "$SCRIPTS_DIR")")"
MODEL_SOURCES="$SCRIPTS_DIR/attribution-model-sources.txt"
ATTRIBUTION_VALUE_FORMAT='^[A-Za-z][A-Za-z0-9_-]*:[A-Za-z0-9]([A-Za-z0-9._@:/-]*[A-Za-z0-9])?$'

# The sources to ask: every line of the list, or, with --only, the one line
# that equals the path given. A path that is no line of the list is refused,
# so no other script runs.
sources_to_ask() {
    local only="$1" source
    if [[ -z "$only" ]]; then
        cat "$MODEL_SOURCES"
        return 0
    fi
    while IFS= read -r source || [[ -n "$source" ]]; do
        if [[ "$source" == "$only" ]]; then
            printf '%s\n' "$source"
            return 0
        fi
    done < "$MODEL_SOURCES"
    return 1
}

attribution_value() {
    local only="$1" source value
    shift
    while IFS= read -r source || [[ -n "$source" ]]; do
        [[ -n "$source" ]] || continue
        value=$("$SMITH_ROOT/$source" "$@" 2>/dev/null) || continue
        if [[ "$value" =~ $ATTRIBUTION_VALUE_FORMAT ]]; then
            printf '%s' "$value"
            return 0
        fi
    done < <(sources_to_ask "$only")
    return 1
}

mode="line"
if [[ "${1:-}" == "value" || "${1:-}" == "line" ]]; then
    mode="$1"
    shift
fi

only=""
if [[ "${1:-}" == "--only" ]]; then
    only="${2:-}"
    if [[ -z "$only" ]] || ! sources_to_ask "$only" >/dev/null; then
        echo "attribution.sh: --only needs the path of a line of attribution-model-sources.txt" >&2
        exit 2
    fi
    shift 2
fi

value=$(attribution_value "$only" "$@") || exit 1

case "$mode" in
    value) printf '%s\n' "$value" ;;
    *)     printf 'Assisted-by: %s\n' "$value" ;;
esac
