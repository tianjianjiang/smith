#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
JOBS="${SMITH_TEST_JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)}"
case "$JOBS" in
  '' | *[!0-9]* | 0)
    echo "SMITH_TEST_JOBS must be a positive whole number, got: $JOBS"
    exit 1
    ;;
esac
DEFAULT_BASE="$(git -C "$HERE" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null)" || DEFAULT_BASE=
[ -n "$DEFAULT_BASE" ] || DEFAULT_BASE=origin/main
usage() {
  echo "usage: sh run.sh [--all | --list | TEST_FILE_OR_FOLDER...]"
  echo "  no arguments   run the tests that changes since $DEFAULT_BASE reach, through run-affected.sh"
  echo "  --all          run every file under tests/ and every *.test.sh that git lists"
  echo "  --jobs         print the number of tests run at the same time, from SMITH_TEST_JOBS"
  echo "  --list         print the path of each of those tests, and fail on a file under tests/ that is not one"
  echo "  TEST_FILE      run exactly that test"
  echo "  FOLDER         run every *.test.sh in that folder"
  exit 2
}
if [ "$1" = --jobs ]; then
  [ "$#" = 1 ] || usage
  echo "$JOBS"
  exit 0
fi
unset GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR
TEMP_PARENT="${TMPDIR:-/tmp}"
LOGS="$(mktemp -d "${TEMP_PARENT%/}/tmp.XXXXXX")" || {
  echo "run: could not make a scratch folder"
  exit 1
}
remove_scratch_after_a_pass() {
  if [ "$1" = 0 ]; then
    chmod -R u+rwx "$LOGS" 2>/dev/null
    rm -rf "$LOGS"
  else
    echo "run: kept the scratch folder $LOGS"
  fi
}
trap 'remove_scratch_after_a_pass "$?"' EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
TMPDIR="$LOGS"
export TMPDIR
below_a_git_folder() {
  folder="$HERE"
  while :; do
    if [ -e "$folder/.git" ]; then
      return 0
    fi
    if [ "$folder" = / ]; then
      return 1
    fi
    folder="$(dirname "$folder")"
  done
}
unreadable_folder() {
  prefix=
  rest="$(dirname "$2")"
  while [ -n "$rest" ] && [ "$rest" != . ]; do
    prefix="${prefix:+$prefix/}${rest%%/*}"
    if [ -d "$1/$prefix" ] && { [ ! -r "$1/$prefix" ] || [ ! -x "$1/$prefix" ]; }; then
      printf '%s\n' "$prefix"
      return 0
    fi
    case "$rest" in */*) rest="${rest#*/}" ;; *) rest= ;; esac
  done
  return 1
}
list_tests() {
  root="$1"
  git -C "$root" -c core.quotepath=off ls-files --cached --others --exclude-standard -- 'tests/*' '*.test.sh' > "$LOGS/listed" 2> "$LOGS/git-error" || {
    echo "run: git could not list the tests of $root: $(cat "$LOGS/git-error")" >&2
    return 1
  }
  LC_ALL=C sort -u "$LOGS/listed" > "$LOGS/sorted"
  : > "$LOGS/listing"
  refused=
  while IFS= read -r path; do
    case "$path" in
      '"'*)
        echo "run: $path holds a line break or another character that git quotes, so it cannot be listed" >&2
        refused=1
        continue
        ;;
    esac
    if [ ! -e "$root/$path" ] && [ ! -L "$root/$path" ]; then
      if folder="$(unreadable_folder "$root" "$path")"; then
        echo "run: the folder $folder cannot be read, so the tests under it cannot be listed" >&2
        refused=1
      fi
      continue
    fi
    case "$path" in
      tests/*)
        inner="${path#tests/}"
        name="$(basename "$inner")"
        case "$name" in
          *.sh) stem="${name%.sh}" ;;
          *.mjs) stem="${name%.mjs}" ;;
          *)
            echo "run: $path is not a test: a file under tests/ ends in .sh or .mjs" >&2
            refused=1
            continue
            ;;
        esac
        subject=
        for candidate in "$root/$(dirname "$inner")/$stem" "$root/$(dirname "$inner")/$stem".*; do
          if [ -e "$candidate" ]; then
            subject=1
            break
          fi
        done
        if [ -z "$subject" ]; then
          echo "run: $path has no subject: no file $(dirname "$inner")/$stem.* exists" >&2
          refused=1
          continue
        fi
        ;;
    esac
    printf '%s\n' "$root/$path" >> "$LOGS/listing"
  done < "$LOGS/sorted"
  [ -z "$refused" ]
}
# The tree of the working tree: HEAD, changes to tracked files and untracked
# files that git does not ignore, in a temporary index that is not the real one.
tree_of() {
  index_file="$LOGS/index-$1"
  if git -C "$ROOT" rev-parse -q --verify HEAD > /dev/null 2>&1; then
    GIT_INDEX_FILE="$index_file" git -C "$ROOT" read-tree HEAD || return 1
  fi
  GIT_INDEX_FILE="$index_file" git -C "$ROOT" add -A > /dev/null 2>&1 || return 1
  GIT_INDEX_FILE="$index_file" git -C "$ROOT" write-tree
}
# Replace the record of this checkout in one step: record_file RESULT REASON TREE.
record_file() {
  git_folder="$(git -C "$ROOT" rev-parse --absolute-git-dir 2> /dev/null)" || return 1
  skipped_count=0
  [ ! -f "$LOGS/skipped-paths" ] || skipped_count="$(wc -l < "$LOGS/skipped-paths" | tr -d ' ')"
  {
    echo "tree=$3"
    echo "result=$1"
    [ -z "$2" ] || echo "reason=$2"
    echo "skipped=$skipped_count"
    if [ -f "$LOGS/skipped-paths" ]; then
      while IFS= read -r skipped_path; do
        echo "skipped_test=$skipped_path"
      done < "$LOGS/skipped-paths"
    fi
    echo "platform=$(uname -s)"
    echo "started=$STARTED"
    echo "ended=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  } > "$git_folder/smith-test-run.$$" 2> /dev/null &&
    mv -f "$git_folder/smith-test-run.$$" "$git_folder/smith-test-run"
}
# Before any test runs, in a checkout: a FAIL record that replaces an older
# record, so an interrupted run never leaves the older PASS standing.
begin_record() {
  ROOT="$(git -C "$HERE" rev-parse --show-toplevel 2> /dev/null)" || ROOT=
  [ -n "$ROOT" ] || return 0
  STARTED="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  if START_TREE="$(tree_of start 2> /dev/null)" && [ -n "$START_TREE" ]; then
    record_file FAIL interrupted "$START_TREE"
  else
    START_TREE=
    record_file FAIL no-tree-snapshot ""
  fi || {
    echo "run: could not write the record of this run, so no test ran" >&2
    exit 1
  }
}
# After the run: the result, for the tree of the start, or tree-changed.
write_record() {
  [ -n "$START_TREE" ] || return 0
  end_tree="$(tree_of end 2> /dev/null)" || end_tree=
  if [ "$end_tree" != "$START_TREE" ]; then
    record_file FAIL tree-changed "$START_TREE"
  elif [ "$1" != 0 ]; then
    record_file FAIL tests-failed "$START_TREE"
  else
    record_file PASS "" "$START_TREE"
  fi || {
    echo "run: could not write the record of this run; the earlier FAIL record stands" >&2
    return 1
  }
}
START_TREE=
case "$1" in
  '')
    [ "$#" = 0 ] || usage
    sh "$HERE/run-affected.sh" "$DEFAULT_BASE"
    exit "$?"
    ;;
  --all)
    [ "$#" = 1 ] || usage
    shift
    begin_record
    ;;
  --list)
    [ "$#" = 1 ] || usage
    ROOT="$(git -C "$HERE" rev-parse --show-toplevel)" || exit 1
    list_tests "$ROOT" || exit 1
    cat "$LOGS/listing"
    exit 0
    ;;
  -*) usage ;;
esac
if [ "$#" = 0 ]; then
  if ROOT="$(git -C "$HERE" rev-parse --show-toplevel 2>"$LOGS/git-error")"; then
    list_tests "$ROOT" || {
      echo "run: could not list the tests"
      exit 1
    }
    while IFS= read -r test_file; do
      set -- "$@" "$test_file"
    done < "$LOGS/listing"
    if [ "$#" = 0 ]; then
      echo "NO TESTS FOUND in the repository"
      exit 1
    fi
  elif below_a_git_folder; then
    echo "run: git could not name the checkout that holds $HERE: $(cat "$LOGS/git-error")"
    exit 1
  else
    set -- "$HERE"
  fi
fi
for argument in "$@"; do
  shift
  [ -n "$argument" ] || usage
  if [ ! -d "$argument" ]; then
    set -- "$@" "$argument"
    continue
  fi
  found=
  for test_file in "$argument"/*.test.sh; do
    if [ -e "$test_file" ] || [ -L "$test_file" ]; then
      set -- "$@" "$test_file"
      found=1
    fi
  done
  if [ -z "$found" ]; then
    echo "NO TESTS FOUND in $argument"
    exit 1
  fi
done
ROOT="$(git -C "$HERE" rev-parse --show-toplevel 2>/dev/null)"
path_from_root() {
  folder="$(cd "$(dirname "$1")" 2>/dev/null && pwd -P)" || {
    printf '%s\n' "$1"
    return
  }
  path="$folder/$(basename "$1")"
  if [ -n "$ROOT" ] && [ "${path#"$ROOT"/}" != "$path" ]; then
    printf '%s\n' "${path#"$ROOT"/}"
  else
    printf '%s\n' "$path"
  fi
}
mkdir -p "$LOGS/logs"
: > "$LOGS/skipped-paths"
index=0
for test_file in "$@"; do
  index=$((index + 1))
  printf '%s\0%s\0' "$LOGS/logs/$index.log" "$test_file"
done | xargs -0 -n 2 -P "$JOBS" sh -c '
  case "$2" in
    *.mjs) node "$2" < /dev/null > "$1" 2>&1 ;;
    *) bash "$2" < /dev/null > "$1" 2>&1 ;;
  esac
  echo "$?" > "$1.status"
' run-one
status=0
index=0
for test_file in "$@"; do
  index=$((index + 1))
  log="$LOGS/logs/$index.log"
  cat "$log"
  if [ "$(cat "$log.status" 2>/dev/null)" != 0 ]; then
    echo "FAIL: $(path_from_root "$test_file") (rerun bash $test_file)"
    status=1
  elif grep -q '^SKIP' "$log"; then
    echo "SKIPPED: $(path_from_root "$test_file") printed a SKIP line and counts as passed" >> "$LOGS/skipped"
    path_from_root "$test_file" >> "$LOGS/skipped-paths"
  fi
done
[ ! -f "$LOGS/skipped" ] || cat "$LOGS/skipped"
write_record "$status" || status=1
[ "$status" = 0 ] && echo "ALL PASS" || echo "SOME FAILED"
exit "$status"
