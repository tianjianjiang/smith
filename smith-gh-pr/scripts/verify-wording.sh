#!/bin/sh
# Checks the approved wording of the pull request skill against its documents.
# Usage: verify-wording.sh «repository root» [«wording file»]
# The wording file is tab-separated, one check per line, `#` starts a comment:
#   «kind» «file» «section» «block» «text»
# kind: has (text is in the scope), lacks (text is not), exact (the scope,
# flattened to one line, equals text), first (the first `## ` heading of
# file equals text).
# file: path from the repository root.
# section: a `## ` heading line that limits the scope to what follows it up to
# the next `## ` heading, or `-` for the whole file.
# block: the start of a line that opens a paragraph, list item or numbered
# step, which limits the scope to that block, or `-` for the whole section.
# A list item or step ends at a bold line, a paragraph does not.
HERE="$(cd "$(dirname "$0")" && pwd)"
if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
  echo "Usage: verify-wording.sh «repository root» [«wording file»]" >&2
  exit 2
fi
ROOT="$1"
WORDING="${2:-$HERE/approved-wording.txt}"
if [ ! -r "$WORDING" ]; then
  echo "verify-wording: FAIL: $WORDING is not readable"
  exit 1
fi

flatten() { tr '\n' ' ' | sed 's/  */ /g; s/^ //; s/ $//'; }

# scope «file» «section» «block»: prints the lines of the scope.
scope() {
  awk -v section="$2" -v block="$3" '
    function opens_other(line) {
      return line ~ /^- / || line ~ /^[0-9]+\. / || line ~ /^## / || (line ~ /^\*\*/ && block ~ /^(- |[0-9]+\. )/)
    }
    section != "-" && !inside_section { if ($0 == section) inside_section = 1; next }
    section != "-" && /^## / { exit }
    block == "-" { print; next }
    !in_block && index($0, block) == 1 { in_block = 1; print; next }
    in_block {
      if ($0 ~ /^[[:space:]]*$/) exit
      if ($0 !~ /^[[:space:]]/ && opens_other($0)) exit
      print
    }
  ' "$1"
}

problems=0
checks=0
number=0
while IFS= read -r line || [ -n "$line" ]; do
  number=$((number + 1))
  case "$line" in ''|'#'*) continue ;; esac
  checks=$((checks + 1))
  fields="$(printf '%s' "$line" | awk -F '\t' '{ print NF }')"
  kind="$(printf '%s' "$line" | cut -f1)"
  file="$(printf '%s' "$line" | cut -f2)"
  section="$(printf '%s' "$line" | cut -f3)"
  block="$(printf '%s' "$line" | cut -f4)"
  text="$(printf '%s' "$line" | cut -f5-)"
  case "$kind" in has | lacks | exact | first) known=1 ;; *) known=0 ;; esac
  if [ "$fields" != 5 ] || [ "$known" = 0 ] || [ -z "$file" ] || [ -z "$section" ] || [ -z "$block" ] || [ -z "$text" ]; then
    echo "MALFORMED line $number: $line"
    problems=$((problems + 1))
    continue
  fi
  label="$kind $file"
  [ "$section" = - ] || label="$label $section"
  [ "$block" = - ] || label="$label $block"
  if [ ! -r "$ROOT/$file" ]; then
    echo "FAIL: $file is not readable: $label: $text"
    problems=$((problems + 1))
    continue
  fi
  if [ "$kind" = first ]; then
    [ "$(grep -m 1 '^## ' "$ROOT/$file")" = "$text" ] || {
      echo "FAIL: $label: the first heading is not $text"
      problems=$((problems + 1))
    }
    continue
  fi
  found="$(scope "$ROOT/$file" "$section" "$block" | flatten)"
  if [ -z "$found" ]; then
    echo "FAIL: no text under $label: $text"
    problems=$((problems + 1))
    continue
  fi
  case "$kind" in
    has) printf '%s\n' "$found" | grep -q -i -F -- "$text" || { echo "FAIL: $label: $text"; problems=$((problems + 1)); } ;;
    lacks) ! printf '%s\n' "$found" | grep -q -i -F -- "$text" || { echo "FAIL: $label: $text"; problems=$((problems + 1)); } ;;
    exact) [ "$found" = "$text" ] || { echo "FAIL: $label: $text"; problems=$((problems + 1)); } ;;
  esac
done < "$WORDING"

if [ "$checks" = 0 ]; then
  echo "verify-wording: FAIL: $WORDING holds no check"
  exit 1
fi
if [ "$problems" -gt 0 ]; then
  echo "verify-wording: FAIL ($problems of $checks checks)"
  exit 1
fi
echo "verify-wording: PASS ($checks checks)"
