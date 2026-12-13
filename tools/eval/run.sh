#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
usage() {
  echo "usage: sh run.sh [--list | --check | EVALUATION_FILE | skill-trigger ARGUMENT... | behaviour ARGUMENT...]"
  echo "  --list             print the kind, path and record names of every evaluation under evals/"
  echo "  --check            verify the SHA256SUMS of every folder under evals/ that holds a record"
  echo "  EVALUATION_FILE    run one *.live-eval.mjs or *.classifier-eval.sh file; a live evaluation"
  echo "                     skips itself unless SMITH_LIVE_CONTEXT_RESET_EVAL=1 is set"
  echo "  skill-trigger      smith-ctx-claude/scripts/skill-trigger-eval.mjs with the arguments"
  echo "  behaviour          smith-skills/scripts/behaviour-eval.mjs with the arguments"
  exit 2
}
[ "$#" -ge 1 ] || usage
TMPD="$(mktemp -d)"
tracked() {
  git -C "$ROOT" -c core.quotepath=off ls-files --cached --others --exclude-standard -- evals > "$TMPD/unsorted" || return 1
  LC_ALL=C sort "$TMPD/unsorted"
}
list() {
  tracked > "$TMPD/files" || { echo "run: git could not list evals/" >&2; return 1; }
  while IFS= read -r path; do
    dir="$(dirname "$path")"
    case "$dir" in
      */SKILL.md) case "${dir%/SKILL.md}" in */SKILL.md/*) continue ;; esac ;;
    esac
    case "$path" in
      *.live-eval.mjs)
        base="$(basename "$path" .live-eval.mjs)"
        records="$(grep -E "^$(printf '%s' "$dir" | sed 's/[.[\*^$/]/\\&/g')/$(printf '%s' "$base" | sed 's/[.[\*^$/]/\\&/g')(\.[^/]*)?\.jsonl?$" "$TMPD/files" | sed 's|.*/||' | paste -sd, -)"
        printf 'live\t%s\t%s\n' "$path" "${records:--}"
        ;;
      *.classifier-eval.sh) printf 'classifier\t%s\t-\n' "$path" ;;
      */SKILL.md/skill-trigger.json) printf 'skill-trigger\t%s\t-\n' "$path" ;;
      evals/*/SKILL.md/eval.yaml | evals/*/SKILL.md/baseline.eval.yaml) printf 'behaviour\t%s\t-\n' "$path" ;;
    esac
  done < "$TMPD/files"
}
check() {
  tracked > "$TMPD/files" || { echo "run: git could not list evals/" >&2; return 1; }
  status=0
  sed 's|/[^/]*$||' "$TMPD/files" | LC_ALL=C sort -u > "$TMPD/dirs"
  while IFS= read -r dir; do
    case "$dir" in */SKILL.md) continue ;; esac
    records="$(grep -E "^$dir/[^/]*\.jsonl?$" "$TMPD/files" | sed 's|.*/||')"
    [ -n "$records" ] || continue
    if [ ! -f "$ROOT/$dir/SHA256SUMS" ]; then
      echo "check: $dir holds records and no SHA256SUMS" >&2
      status=1
      continue
    fi
    for record in $records; do
      grep -qF "  $record" "$ROOT/$dir/SHA256SUMS" || { echo "check: $dir/$record is not listed in SHA256SUMS" >&2; status=1; }
    done
    (cd "$ROOT/$dir" && shasum -a 256 -c SHA256SUMS > /dev/null 2>&1) || { echo "check: a checksum of $dir differs or its file is missing" >&2; status=1; }
  done < "$TMPD/dirs"
  return $status
}
case "$1" in
  --list) [ "$#" = 1 ] || usage; list ;;
  --check) [ "$#" = 1 ] || usage; check ;;
  skill-trigger) shift; exec node "$ROOT/smith-ctx-claude/scripts/skill-trigger-eval.mjs" "$@" ;;
  behaviour) shift; exec node "$ROOT/smith-skills/scripts/behaviour-eval.mjs" "$@" ;;
  evals/*.live-eval.mjs) [ "$#" = 1 ] || usage; [ -f "$ROOT/$1" ] || { echo "run: $1 does not exist" >&2; exit 2; }; exec node "$ROOT/$1" ;;
  evals/*.classifier-eval.sh) [ "$#" = 1 ] || usage; [ -f "$ROOT/$1" ] || { echo "run: $1 does not exist" >&2; exit 2; }; exec sh "$ROOT/$1" ;;
  *) echo "run: $1 is no evaluation under evals/" >&2; usage ;;
esac
