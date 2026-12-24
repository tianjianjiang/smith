#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
SCRIPT="$HERE/../../../smith-checkpoint/scripts/write-checkpoint.sh"

SHIM="$(scratch_folder)"
trap 'chmod -R u+w "$SHIM" 2>/dev/null' EXIT
fail() { echo "FAIL: $1"; exit 1; }

unset BASIC_MEMORY_CONFIG_DIR BASIC_MEMORY_HOME BASIC_MEMORY_MCP_PROJECT
export CLAUDE_CONFIG_DIR="$SHIM/claude-home"
mkdir -p "$CLAUDE_CONFIG_DIR/plans"
SUITE_MARKER="$(basename "$SHIM")"
leaked_real_flags() { grep -lF -- "$SUITE_MARKER" "$HOME/.claude/plans"/.pending-memory-restore-* 2>/dev/null; }

cat > "$SHIM/uvx" <<'EOF'
#!/bin/sh
argv="$(basename "$0") $*"

value_after() {
  token="$1"; shift
  found=0
  for arg in "$@"; do
    if [ "$found" = "1" ]; then
      printf '%s' "$arg"
      return 0
    fi
    [ "$arg" = "$token" ] && found=1
  done
}

store_key() {
  printf '%s' "$1" | tr -c 'A-Za-z0-9_.-' '_'
}

drop_history() {
  marker="$UVX_LOG_DIR/dropped_once"
  if [ "$2" = "truncate" ]; then
    printf '%s' "$1" | sed '$d'
  elif [ "$2" = "empty" ]; then
    :
  elif [ "$2" = "always" ] || { [ "$2" = "once" ] && [ ! -e "$marker" ] && : > "$marker"; }; then
    printf '%s' "$1" | awk '/^## [0-9][0-9][0-9][0-9]-/ { n++ } n < 2 { print }'
  else
    printf '%s' "$1"
  fi
}

meet_other_write() {
  [ -n "${RENDEZVOUS:-}" ] || return 0
  : > "$RENDEZVOUS/$1"
  tries=0
  while [ ! -e "$RENDEZVOUS/$2" ]; do
    tries=$((tries + 1))
    [ "$tries" -lt 100 ] || { echo "the other backend was not writing at the same time" >&2; exit 1; }
    sleep 0.1
  done
}

case "$argv" in
  *"serena memories read"*)
    label=$(value_after read "$@")
    printf '%s\n' "$argv" >> "$UVX_LOG_DIR/serena_read.argv"
    store="$UVX_LOG_DIR/store_serena_$(store_key "$label")"
    if [ "${SERENA_READ_BROKEN:-0}" = "1" ]; then
      echo "connection reset by peer" >&2
      exit 1
    fi
    if [ -f "$store" ]; then
      [ "${SERENA_READ_NOISE:-0}" = "1" ] && echo "Resolved 1 package in 3ms" >&2
      [ "${SERENA_READ_LEADING_BLANK:-0}" = "1" ] && printf '\n\n'
      cat "$store"
      exit 0
    fi
    echo "Memory named '$label' not found" >&2
    exit 1
    ;;
  *"serena memories write"*)
    label=$(value_after write "$@")
    content=$(value_after --content "$@")
    store="$UVX_LOG_DIR/store_serena_$(store_key "$label")"
    printf '%s\n' "$argv" > "$UVX_LOG_DIR/serena.argv"
    printf '%s' "$content" > "$UVX_LOG_DIR/serena.content"
    meet_other_write serena basic-memory
    [ "${SERENA_KILLS_WRITER:-0}" = "1" ] && { kill -9 "$PPID"; exit 1; }
    [ "${SERENA_FAIL:-0}" = "1" ] && { echo "serena write failed" >&2; exit 1; }
    drop_history "$content" "${SERENA_WRITE_DROPS_HISTORY:-0}" > "$store"
    exit 0
    ;;
  "uvx "*"basic-memory"*)
    printf '%s\n' "$argv" >> "$UVX_LOG_DIR/uvx_bm.argv"
    echo "basic-memory must run from the installed tool, not uvx" >&2
    exit 1
    ;;
  *"basic-memory tool read --help"*)
    [ "${BM_LEGACY:-0}" = "1" ] && { echo "Error: No such command 'read'." >&2; exit 2; }
    exit 0
    ;;
  *"basic-memory tool read "*)
    title=$(value_after read "$@")
    title="${title##*/}"
    store="$UVX_LOG_DIR/store_bm_$(store_key "$title")"
    folder_store="$UVX_LOG_DIR/store_bm_folder_$(store_key "$title")"
    printf '%s\n' "$argv" >> "$UVX_LOG_DIR/bm_read.argv"
    if [ "${BM_READ_BROKEN:-0}" = "1" ]; then
      echo "connection reset by peer" >&2
      exit 1
    fi
    if [ "${BM_READ_MISSING:-note}" = "project" ]; then
      echo "Error: Project not found: 'nosuch'" >&2
      exit 1
    fi
    if [ "${BM_READ_MISSING:-note}" = "json-other" ]; then
      echo 'Error: {"error": "INTERNAL_ERROR", "message": "database is locked"}' >&2
      exit 1
    fi
    case " $* " in *" --json "*) json=1 ;; *) json=0 ;; esac
    case " $* " in *" --no-include-frontmatter "*) frontmatter=0 ;; *) frontmatter=1 ;; esac
    if [ ! -f "$store" ]; then
      if [ "$json" = "1" ]; then
        printf 'Error: {"error": "NOT_FOUND", "message": "No note matches %s in project main.", "try_instead": "bm_search(query=%s, project=main)"}\n' "$title" "$title" >&2
      else
        printf 'Error: NOT_FOUND: No note matches %s in project main.\n' "$title" >&2
      fi
      exit 1
    fi
    [ "${BM_READ_NOISE:-0}" = "1" ] && echo "Resolved 1 package in 3ms" >&2
    if [ -f "$folder_store" ]; then
      folder=$(cat "$folder_store")
    else
      folder="projects/$(basename "$PWD")"
    fi
    lead=""
    [ "${BM_READ_LEADING_BLANK:-0}" = "1" ] && lead="$(printf '\n\n.')" && lead="${lead%.}"
    frontmatter_text=""
    [ "$frontmatter" = "1" ] && frontmatter_text="$(printf -- '---\ntitle: %s\ntype: guide\n---\n.' "$title")" && frontmatter_text="${frontmatter_text%.}"
    if [ "$json" = "1" ]; then
      jq -Rs --arg title "$title" --arg file_path "$folder/$title.md" --arg lead "$frontmatter_text$lead" '{title: $title, file_path: $file_path, content: ($lead + .)}' < "$store"
    else
      printf '%s' "$frontmatter_text$lead"
      cat "$store"
    fi
    exit 0
    ;;
  *"basic-memory tool write "*)
    case " $* " in *" --folder "*|*" --type "*) echo "No such option: --folder / --type" >&2; exit 2 ;; esac
    title=$(value_after --title "$@")
    folder=$(value_after --directory "$@")
    content=$(value_after --content "$@")
    store="$UVX_LOG_DIR/store_bm_$(store_key "$title")"
    folder_store="$UVX_LOG_DIR/store_bm_folder_$(store_key "$title")"
    printf '%s\n' "$argv" > "$UVX_LOG_DIR/bm.argv"
    printf '%s' "$content" > "$UVX_LOG_DIR/bm.content"
    meet_other_write basic-memory serena
    if [ -n "${BM_SPOILS_BACKUP:-}" ]; then
      for backup in "$CLAUDE_CONFIG_DIR/checkpoint-backups/$BM_SPOILS_LABEL"/*-serena.md; do
        if [ "$BM_SPOILS_BACKUP" = unreadable ]; then
          chmod 000 "$backup"
        else
          mv "$backup" "$(mktemp -d "${TMPDIR:-/tmp}/smith.XXXXXX")/" && : > "$backup"
        fi
      done
      echo "write failed" >&2
      exit 1
    fi
    if [ -n "${BM_ONE_WRITE:-}" ]; then
      [ ! -e "$BM_ONE_WRITE" ] || { echo "write failed" >&2; exit 1; }
      : > "$BM_ONE_WRITE"
    fi
    [ "${BM_FAIL:-0}" = "1" ] && { echo "write failed" >&2; exit 1; }
    drop_history "$content" "${BM_WRITE_DROPS_HISTORY:-0}" > "$store"
    printf '%s' "$folder" > "$folder_store"
    case " $* " in
      *" --json "*) printf '{"action": "updated", "permalink": "%s/%s"}\n' "$folder" "$(store_key "$title")" ;;
      *) printf 'Updated %s/%s.md\npermalink: %s/%s\n' "$folder" "$title" "$folder" "$(store_key "$title")" ;;
    esac
    exit 0
    ;;
  *"serena memories delete"*)
    label=$(value_after delete "$@")
    printf '%s\n' "$argv" >> "$UVX_LOG_DIR/serena_delete.argv"
    store="$UVX_LOG_DIR/store_serena_$(store_key "$label")"
    [ ! -e "$store" ] || mv "$store" "$(mktemp -d "${TMPDIR:-/tmp}/smith.XXXXXX")" || exit 1
    exit 0
    ;;
  *"basic-memory tool delete "*)
    title=$(value_after --identifier "$@")
    [ -n "$title" ] || { echo "Missing option --identifier" >&2; exit 2; }
    title="${title##*/}"
    printf '%s\n' "$argv" >> "$UVX_LOG_DIR/bm_delete.argv"
    store="$UVX_LOG_DIR/store_bm_$(store_key "$title")"
    [ -f "$store" ] || { printf 'Error: {"error": "NOT_FOUND", "message": "No note matches %s"}\n' "$title" >&2; exit 1; }
    folder_store="$UVX_LOG_DIR/store_bm_folder_$(store_key "$title")"
    mv "$store" "$(mktemp -d "${TMPDIR:-/tmp}/smith.XXXXXX")" || exit 1
    [ ! -e "$folder_store" ] || mv "$folder_store" "$(mktemp -d "${TMPDIR:-/tmp}/smith.XXXXXX")" || exit 1
    exit 0
    ;;
esac
exit 0
EOF
chmod +x "$SHIM/uvx"
ln -s uvx "$SHIM/basic-memory"
export PATH="$SHIM:$PATH"
export UVX_LOG_DIR="$SHIM"

run_script() {
  label="$1"; shift
  (cd "$SHIM" && bash "$SCRIPT" "$label" "$@")
}

reset_logs() {
  for log in "$SHIM/serena.argv" "$SHIM/serena.content" "$SHIM/bm.argv" "$SHIM/bm.content" "$SHIM/serena_read.argv" "$SHIM/bm_read.argv" "$SHIM/serena_delete.argv" "$SHIM/bm_delete.argv"; do
    [ ! -e "$log" ] || mv "$log" "$(scratch_folder)" || fail "could not move away: $log"
  done
}

make_fake_repo_root() {
  mkdir -p "$1/smith-checkpoint/scripts"
  cp "$SCRIPT" "$1/smith-checkpoint/scripts/write-checkpoint.sh"
  cp "$HERE/../../../smith-checkpoint/scripts/audit-checkpoint.sh" "$1/smith-checkpoint/scripts/audit-checkpoint.sh"
}

install_reload_sibling() {
  root="$1"; mode="${2:-executable}"
  mkdir -p "$root/smith-ctx-claude/scripts"
  cat > "$root/smith-ctx-claude/scripts/write-reload-flag.sh"
  if [ "$mode" = executable ]; then
    chmod +x "$root/smith-ctx-claude/scripts/write-reload-flag.sh"
  fi
}

run_script_from_tree() {
  root="$1"; shift
  (cd "$SHIM" && bash "$root/smith-checkpoint/scripts/write-checkpoint.sh" "$@")
}

reset_logs
out=$(run_script test_label_success "plan=/tmp/plan.md" 2>"$SHIM/stderr") || fail "success path: script exited non-zero: $(cat "$SHIM/stderr")"
grep -q -- '--overwrite' "$SHIM/bm.argv" || fail "write argv must pass --overwrite so it succeeds whether or not the note already exists: $(cat "$SHIM/bm.argv")"
head -n 1 "$SHIM/bm.argv" | grep -q '^basic-memory tool write ' || fail "the write must run the installed basic-memory executable (the same version as the MCP server) with the 1.0 tool write command: $(cat "$SHIM/bm.argv")"
grep -q -- ' --json' "$SHIM/bm.argv" || fail "the write must pass --json, or basic-memory 1.0 prints text the permalink cannot be parsed from: $(cat "$SHIM/bm.argv")"
grep -q -- '--note-type guide' "$SHIM/bm.argv" || fail "the write must set the note type with the 1.0 --note-type option: $(cat "$SHIM/bm.argv")"
[ -s "$SHIM/bm_read.argv" ] && ! grep -qv '^basic-memory tool read ' "$SHIM/bm_read.argv" || fail "every read must run the installed basic-memory executable with the 1.0 tool read command: $(cat "$SHIM/bm_read.argv")"
! grep -qvE -- ' --json( |$)' "$SHIM/bm_read.argv" && ! grep -qvE -- ' --no-include-frontmatter( |$)' "$SHIM/bm_read.argv" || fail "every read must pass --json and --no-include-frontmatter, or basic-memory 1.0 returns plain text with the frontmatter prepended: $(cat "$SHIM/bm_read.argv")"
[ ! -e "$SHIM/uvx_bm.argv" ] || fail "basic-memory must never run through uvx, whose cached version can differ from the MCP server's: $(cat "$SHIM/uvx_bm.argv")"
cmp -s "$SHIM/serena.content" "$SHIM/bm.content" || fail "fresh checkpoint: Serena and Basic-Memory must receive identical content"
[ -s "$SHIM/serena.content" ] || fail "content passed to backends is empty"
[ "$(grep -c '^# test_label_success$' "$SHIM/serena.content")" = 1 ] || fail "fresh checkpoint must carry exactly one title line"
echo "$out" | grep -qF -- "Basic-Memory: projects/$(basename "$SHIM")/Test_Label_Success" || fail "reload block missing permalink: $out"

reset_logs
( export BM_FAIL=1; run_script test_label_failure >/dev/null 2>"$SHIM/stderr" ) && fail "failure path: script exited zero when the Basic-Memory write failed"
grep -q 'Basic-Memory write failed' "$SHIM/stderr" || fail "failure path: missing error message: $(cat "$SHIM/stderr")"
grep -qF 'Error: Serena held no prior document, so the one this checkpoint created was removed' "$SHIM/stderr" || fail "failure path: a first checkpoint's Serena memory must be removed when Basic-Memory fails: $(cat "$SHIM/stderr")"
[ ! -e "$SHIM/store_serena_test_label_failure" ] || fail "failure path: Serena must not keep an entry Basic-Memory lacks"

reset_logs
( export SERENA_FAIL=1; run_script test_label_serenafailure >/dev/null 2>"$SHIM/stderr" ) && fail "Serena failure path: script exited zero when serena write failed"
grep -q 'Serena write failed' "$SHIM/stderr" || fail "Serena failure path: missing error message: $(cat "$SHIM/stderr")"
grep -qF 'Error: Serena write failed; rolling Basic-Memory back' "$SHIM/stderr" || fail "Serena failure path: Basic-Memory must be rolled back: $(cat "$SHIM/stderr")"
[ ! -e "$SHIM/store_bm_Test_Label_Serenafailure" ] || fail "Serena failure path: Basic-Memory must not keep an entry Serena lacks"

reset_logs
RENDEZVOUS="$(scratch_folder)"
(export RENDEZVOUS; run_script test_label_parallel >/dev/null 2>"$SHIM/stderr") || fail "parallel: both writes must run at the same time: $(cat "$SHIM/stderr")"

reset_logs
printf '## Completed\n- [x] first session thing\n' > "$SHIM/body1.md"
run_script test_label_accumulate "body=$SHIM/body1.md" >/dev/null 2>"$SHIM/stderr1" || fail "accumulate first call: script exited non-zero: $(cat "$SHIM/stderr1")"
grep -q 'basic-memory tool write ' "$SHIM/bm.argv" || fail "accumulate first call must write via tool write: $(cat "$SHIM/bm.argv")"

printf '## Completed\n- [x] second session thing\n' > "$SHIM/body2.md"
run_script test_label_accumulate "body=$SHIM/body2.md" >/dev/null 2>"$SHIM/stderr2" || fail "accumulate second call: script exited non-zero: $(cat "$SHIM/stderr2")"
grep -q -- '--overwrite' "$SHIM/bm.argv" || fail "second checkpoint must still pass --overwrite to tool write: $(cat "$SHIM/bm.argv")"
grep -qF -- 'first session thing' "$SHIM/serena.content" || fail "accumulation must not drop the first checkpoint's facts from Serena: $(cat "$SHIM/serena.content")"
grep -qF -- 'second session thing' "$SHIM/serena.content" || fail "accumulation must include the new checkpoint's facts in Serena"
[ "$(grep -c '^# test_label_accumulate$' "$SHIM/serena.content")" = 1 ] || fail "accumulated Serena document must carry exactly one title line, not one per checkpoint: $(cat "$SHIM/serena.content")"
newest_line=$(grep -n 'second session thing' "$SHIM/serena.content" | cut -d: -f1)
oldest_line=$(grep -n 'first session thing' "$SHIM/serena.content" | cut -d: -f1)
[ "$newest_line" -lt "$oldest_line" ] || fail "most recent checkpoint must be prepended (newest first) in Serena: $(cat "$SHIM/serena.content")"
grep -qF -- 'first session thing' "$SHIM/bm.content" || fail "accumulation must not drop the first checkpoint's facts from Basic-Memory: $(cat "$SHIM/bm.content")"
grep -qF -- 'second session thing' "$SHIM/bm.content" || fail "accumulation must include the new checkpoint's facts in Basic-Memory"
[ "$(grep -c '^# test_label_accumulate$' "$SHIM/bm.content")" = 1 ] || fail "accumulated Basic-Memory document must carry exactly one title line, not have it pushed down by the new entry: $(cat "$SHIM/bm.content")"
bm_newest_line=$(grep -n 'second session thing' "$SHIM/bm.content" | cut -d: -f1)
bm_oldest_line=$(grep -n 'first session thing' "$SHIM/bm.content" | cut -d: -f1)
[ "$bm_newest_line" -lt "$bm_oldest_line" ] || fail "most recent checkpoint must be prepended (newest first) in Basic-Memory: $(cat "$SHIM/bm.content")"
cmp -s "$SHIM/serena.content" "$SHIM/bm.content" || fail "accumulate second call: Serena and Basic-Memory must receive identical merged content"
[ "$(wc -l < "$SHIM/serena_read.argv" | tr -d ' ')" = 4 ] || fail "each checkpoint must read Serena before writing and once more to verify the write: $(cat "$SHIM/serena_read.argv")"
[ "$(wc -l < "$SHIM/bm_read.argv" | tr -d ' ')" = 4 ] || fail "each checkpoint must read Basic-Memory before writing and once more to verify the write: $(cat "$SHIM/bm_read.argv")"

assert_existing_note_folder_reused() {
  local label="$1" title_key="$2" seeded_folder="$3"
  reset_logs
  printf '# %s\n- [x] prior fact from folder %s\n' "$label" "$seeded_folder" > "$SHIM/store_bm_${title_key}"
  printf '%s' "$seeded_folder" > "$SHIM/store_bm_folder_${title_key}"
  run_script "$label" >/dev/null 2>"$SHIM/stderr" || fail "$label: script exited non-zero: $(cat "$SHIM/stderr")"
  grep -qF -- "--directory $seeded_folder" "$SHIM/bm.argv" || fail "$label: an existing note's own folder ($seeded_folder) must be reused, not the default projects/<project> scheme: $(cat "$SHIM/bm.argv")"
  grep -qF -- "prior fact from folder $seeded_folder" "$SHIM/bm.content" || fail "$label: prior content must still be merged in: $(cat "$SHIM/bm.content")"
}

assert_existing_note_folder_reused test_label_customfolder Test_Label_Customfolder smith
assert_existing_note_folder_reused test_label_rootfolder Test_Label_Rootfolder .

assert_existing_note_folder_reused test_label_folderaccumulate Test_Label_Folderaccumulate smith
run_script test_label_folderaccumulate >/dev/null 2>"$SHIM/stderr" || fail "folder-accumulate second call: script exited non-zero: $(cat "$SHIM/stderr")"
grep -qF -- '--directory smith' "$SHIM/bm.argv" || fail "a second checkpoint on a custom-folder note must not drift back to the default projects/<project> folder: $(cat "$SHIM/bm.argv")"

reset_logs
run_script test_label_newnote >/dev/null 2>"$SHIM/stderr" || fail "new-note path: script exited non-zero: $(cat "$SHIM/stderr")"
grep -qF -- "--directory projects/$(basename "$SHIM")" "$SHIM/bm.argv" || fail "a brand-new note with no prior folder must still default to projects/<project>: $(cat "$SHIM/bm.argv")"

reset_logs
printf '# test_label_titleonly\n' > "$SHIM/store_serena_test_label_titleonly"
printf '# test_label_titleonly\n' > "$SHIM/store_bm_Test_Label_Titleonly"
printf '## Completed\n- [x] after a title-only prior memory\n' > "$SHIM/body_titleonly.md"
run_script test_label_titleonly "body=$SHIM/body_titleonly.md" >/dev/null 2>"$SHIM/stderr" || fail "title-only prior memory: script exited non-zero: $(cat "$SHIM/stderr")"
[ "$(grep -c '^# test_label_titleonly$' "$SHIM/serena.content")" = 1 ] || fail "a prior memory containing only the title line must not be duplicated into the merged document: $(cat "$SHIM/serena.content")"
[ "$(grep -c '^# test_label_titleonly$' "$SHIM/bm.content")" = 1 ] || fail "a prior Basic-Memory note containing only the title line must not be duplicated into the merged document: $(cat "$SHIM/bm.content")"

reset_logs
printf '## Completed\n- [x] before the broken read\n' > "$SHIM/body_beforebreak.md"
run_script test_label_readbroken "body=$SHIM/body_beforebreak.md" >/dev/null 2>"$SHIM/stderr" || fail "readbroken seed: script exited non-zero: $(cat "$SHIM/stderr")"
mv "$SHIM/serena.argv" "$SHIM/serena.content" "$(scratch_folder)"
( export SERENA_READ_BROKEN=1; run_script test_label_readbroken "body=$SHIM/body_beforebreak.md" >/dev/null 2>"$SHIM/stderr" ) && fail "a genuine Serena read failure must abort the checkpoint, not silently drop prior history"
grep -qi 'could not read existing Serena memory' "$SHIM/stderr" || fail "a genuine Serena read failure must be reported: $(cat "$SHIM/stderr")"
[ ! -e "$SHIM/serena.content" ] || fail "a genuine Serena read failure must not proceed to overwrite the memory"
grep -qF -- 'before the broken read' "$SHIM/store_serena_test_label_readbroken" || fail "a genuine Serena read failure must leave prior history intact"

reset_logs
printf '## Completed\n- [x] before the broken bm read\n' > "$SHIM/body_bmbeforebreak.md"
run_script test_label_bmreadbroken "body=$SHIM/body_bmbeforebreak.md" >/dev/null 2>"$SHIM/stderr" || fail "bm-readbroken seed: script exited non-zero: $(cat "$SHIM/stderr")"
mv "$SHIM/bm.argv" "$SHIM/bm.content" "$(scratch_folder)"
( export BM_READ_BROKEN=1; run_script test_label_bmreadbroken "body=$SHIM/body_bmbeforebreak.md" >/dev/null 2>"$SHIM/stderr" ) && fail "a genuine Basic-Memory read failure must abort the checkpoint, not silently drop prior history"
grep -qi 'could not read existing Basic-Memory note' "$SHIM/stderr" || fail "a genuine Basic-Memory read failure must be reported: $(cat "$SHIM/stderr")"
[ ! -e "$SHIM/bm.content" ] || fail "a genuine Basic-Memory read failure must not proceed to overwrite the note"
grep -qF -- 'before the broken bm read' "$SHIM/store_bm_Test_Label_Bmreadbroken" || fail "a genuine Basic-Memory read failure must leave prior history intact"
grep -qF 'Error: Serena restored from' "$SHIM/stderr" || fail "a Basic-Memory read failure must roll Serena back: $(cat "$SHIM/stderr")"
[ "$(grep -c '^## [0-9]' "$SHIM/store_serena_test_label_bmreadbroken")" = 1 ] || fail "a Basic-Memory read failure must leave Serena with its one prior entry"

reset_logs
printf '## Completed\n- [x] before the noisy read\n' > "$SHIM/body_beforenoise.md"
run_script test_label_readnoise "body=$SHIM/body_beforenoise.md" >/dev/null 2>"$SHIM/stderr" || fail "readnoise seed: script exited non-zero: $(cat "$SHIM/stderr")"
printf '## Completed\n- [x] after the noisy read\n' > "$SHIM/body_afternoise.md"
( export SERENA_READ_NOISE=1; run_script test_label_readnoise "body=$SHIM/body_afternoise.md" >/dev/null 2>"$SHIM/stderr" ) || fail "readnoise second call: script exited non-zero: $(cat "$SHIM/stderr")"
grep -qi 'Resolved 1 package' "$SHIM/serena.content" && fail "stderr noise from a successful uvx read must not be merged into the memory content: $(cat "$SHIM/serena.content")"
[ "$(grep -c '^# test_label_readnoise$' "$SHIM/serena.content")" = 1 ] || fail "stderr noise on a successful read must not corrupt the title line: $(cat "$SHIM/serena.content")"

reset_logs
printf '## Completed\n- [x] before the bm noisy read\n' > "$SHIM/body_bmbeforenoise.md"
run_script test_label_bmreadnoise "body=$SHIM/body_bmbeforenoise.md" >/dev/null 2>"$SHIM/stderr" || fail "bm-readnoise seed: script exited non-zero: $(cat "$SHIM/stderr")"
printf '## Completed\n- [x] after the bm noisy read\n' > "$SHIM/body_bmafternoise.md"
( export BM_READ_NOISE=1; run_script test_label_bmreadnoise "body=$SHIM/body_bmafternoise.md" >/dev/null 2>"$SHIM/stderr" ) || fail "bm-readnoise second call: script exited non-zero: $(cat "$SHIM/stderr")"
grep -qi 'Resolved 1 package' "$SHIM/bm.content" && fail "stderr noise from a successful Basic-Memory read must not be merged into the note content: $(cat "$SHIM/bm.content")"
[ "$(grep -c '^# test_label_bmreadnoise$' "$SHIM/bm.content")" = 1 ] || fail "stderr noise on a successful Basic-Memory read must not corrupt the title line: $(cat "$SHIM/bm.content")"

reset_logs
printf '\n\n# test_label_leadingblank\n' > "$SHIM/store_serena_test_label_leadingblank"
printf '\n\n# test_label_leadingblank\n' > "$SHIM/store_bm_Test_Label_Leadingblank"
printf '## Completed\n- [x] after a leading-blank-line prior note\n' > "$SHIM/body_leadingblank.md"
run_script test_label_leadingblank "body=$SHIM/body_leadingblank.md" >/dev/null 2>"$SHIM/stderr" || fail "leading-blank-line prior note: script exited non-zero: $(cat "$SHIM/stderr")"
[ "$(grep -c '^# test_label_leadingblank$' "$SHIM/serena.content")" = 1 ] || fail "a prior Serena memory whose title line is preceded by blank lines must not be duplicated into the merged document: $(cat "$SHIM/serena.content")"
[ "$(grep -c '^# test_label_leadingblank$' "$SHIM/bm.content")" = 1 ] || fail "a prior Basic-Memory note whose title line is preceded by blank lines must not be duplicated into the merged document: $(cat "$SHIM/bm.content")"

reset_logs
BASH_BIN="$(command -v bash)"
FAKE_PATH_NO_JQ="$SHIM/no-jq-path"
mkdir -p "$FAKE_PATH_NO_JQ"
ln -s "$SHIM/uvx" "$FAKE_PATH_NO_JQ/uvx"
(PATH="$FAKE_PATH_NO_JQ" "$BASH_BIN" "$SCRIPT" test_label_nojq) >/dev/null 2>"$SHIM/stderr" && fail "a missing jq dependency must make the script exit non-zero"
grep -qi 'jq is required' "$SHIM/stderr" || fail "a missing jq dependency must be reported: $(cat "$SHIM/stderr")"

reset_logs
FAKE_PATH_NO_BM="$SHIM/no-basic-memory-path"
mkdir -p "$FAKE_PATH_NO_BM"
ln -s "$SHIM/uvx" "$FAKE_PATH_NO_BM/uvx"
ln -s "$(command -v jq)" "$FAKE_PATH_NO_BM/jq"
(PATH="$FAKE_PATH_NO_BM" "$BASH_BIN" "$SCRIPT" test_label_nobm) >/dev/null 2>"$SHIM/stderr" && fail "a missing basic-memory executable must make the script exit non-zero"
grep -qF 'uv tool install basic-memory' "$SHIM/stderr" || fail "a missing basic-memory executable must be reported with how to install it: $(cat "$SHIM/stderr")"
[ -e "$SHIM/serena.argv" ] || [ -e "$SHIM/serena_read.argv" ] || [ -e "$SHIM/uvx_bm.argv" ] && fail "a missing basic-memory executable must stop the script before any backend is touched"

reset_logs
( export BM_LEGACY=1; run_script test_label_legacybm ) >/dev/null 2>"$SHIM/stderr" && fail "a basic-memory older than 1.0 must make the script exit non-zero"
grep -qF 'basic-memory 1.0 or later is required' "$SHIM/stderr" || fail "a basic-memory older than 1.0 must be reported as a version problem: $(cat "$SHIM/stderr")"
[ -e "$SHIM/serena.argv" ] || [ -e "$SHIM/serena_read.argv" ] && fail "a basic-memory older than 1.0 must stop the script before any backend is touched"

reset_logs
run_script test_label_outside_git "plan=/tmp/plan.md" >/dev/null 2>"$SHIM/stderr" || fail "outside-git path: script exited non-zero: $(cat "$SHIM/stderr")"
grep -q -- 'serena memories write test_label_outside_git --content' "$SHIM/serena.argv" || fail "outside git: serena argv should carry no project: $(cat "$SHIM/serena.argv")"
grep -qF -- "--directory projects/$(basename "$SHIM")" "$SHIM/bm.argv" || fail "outside git: folder should default to the current directory name: $(cat "$SHIM/bm.argv")"

reset_logs
REPO="$SHIM/primary-repo"
git init -q "$REPO" && (cd "$REPO" && git -c user.email=t@t -c user.name=t commit -q --allow-empty -m init)
git -C "$REPO" worktree add -q "$REPO/.claude/worktrees/wt" -b wt
PRIMARY="$(cd "$REPO" && pwd -P)"
wt_out=$(cd "$REPO/.claude/worktrees/wt" && bash "$SCRIPT" test_label_worktree "plan=/tmp/plan.md" 2>"$SHIM/stderr") || fail "worktree path: script exited non-zero: $(cat "$SHIM/stderr")"
echo "$wt_out" | grep -qF -- "- Serena: $PRIMARY/.serena/memories/test_label_worktree.md" || fail "reload block must name the Serena memory file by absolute path: $wt_out"
grep -qF -- "serena memories write test_label_worktree $PRIMARY --content" "$SHIM/serena.argv" || fail "worktree: serena argv should name the primary checkout: $(cat "$SHIM/serena.argv")"
grep -q -- '--directory projects/primary-repo' "$SHIM/bm.argv" || fail "worktree: folder should use the primary checkout name: $(cat "$SHIM/bm.argv")"

reset_logs
PLAN="$SHIM/groovy-greeting-pearl.md"
printf '# Fix checkpoint body — Plan\n\n- [x] done item\n- [ ] first pending\n- [ ] second pending\n' > "$PLAN"
BODY="$SHIM/body.md"
printf '## Completed\n- [x] resolved primary checkout (`%s:13`)\n\n## Related\n- Serena: `sibling_memory_name`\n' "$SCRIPT" > "$BODY"
run_script test_label_body "plan=$PLAN" "body=$BODY" >/dev/null 2>"$SHIM/stderr" || fail "body path: script exited non-zero: $(cat "$SHIM/stderr")"
grep -qF -- "- [x] resolved primary checkout (\`$SCRIPT:13\`)" "$SHIM/serena.content" || fail "body file content missing from Serena payload: $(cat "$SHIM/serena.content")"
grep -q 'sibling_memory_name' "$SHIM/bm.content" || fail "body Related entries missing from Basic-Memory payload"
grep -qF -- "- Plan: $PLAN" "$SHIM/serena.content" || fail "plan path must still be listed under Related"
[ "$(grep -c '^## Related' "$SHIM/serena.content")" = 1 ] || fail "Related heading must appear exactly once: $(cat "$SHIM/serena.content")"
grep -qi 'zero tokens' "$SHIM/serena.content" && fail "placeholder sentence must not appear when a body is given"
cmp -s "$SHIM/serena.content" "$SHIM/bm.content" || fail "body path: fresh checkpoint, Serena and Basic-Memory must receive identical content"

reset_logs
BIG_BODY="$SHIM/big-body.md"
printf '## Completed\n' > "$BIG_BODY"
awk 'BEGIN { for (i = 1; i <= 100; i++) print "- [x] padding line to exceed the compression budget" }' >> "$BIG_BODY"
run_script test_label_bigbody "body=$BIG_BODY" >/dev/null 2>"$SHIM/stderr" || fail "big-body path: script exited non-zero: $(cat "$SHIM/stderr")"
grep -qi 'guideline ~1600' "$SHIM/stderr" || fail "a body over the compression budget must warn: $(cat "$SHIM/stderr")"

reset_logs
run_script test_label_smallbody "body=$BODY" >/dev/null 2>"$SHIM/stderr" || fail "small-body path: script exited non-zero: $(cat "$SHIM/stderr")"
grep -qi 'guideline ~1600' "$SHIM/stderr" && fail "a body under the compression budget must not warn: $(cat "$SHIM/stderr")"

reset_logs
run_script test_label_nobody "plan=$PLAN" >/dev/null 2>"$SHIM/stderr" || fail "no-body path: script exited non-zero: $(cat "$SHIM/stderr")"
grep -q 'Fix checkpoint body' "$SHIM/serena.content" || fail "no-body fallback must carry the plan title: $(cat "$SHIM/serena.content")"
grep -qF -- '- [ ] first pending' "$SHIM/serena.content" || fail "no-body fallback must list pending plan items"
grep -qF -- '- [x] done item' "$SHIM/serena.content" && fail "no-body fallback must not list completed plan items"
grep -qi 'zero tokens' "$SHIM/serena.content" && fail "placeholder sentence must not appear in the fallback body"
grep -qi 'Load context from plan file' "$SHIM/serena.content" && fail "placeholder next-step sentence must not appear in the fallback body"

reset_logs
BODY_MID="$SHIM/body-related-mid.md"
printf '## Completed\n- [x] thing\n\n## Related\n- Serena: `sibling`\n\n## Next\nresume here\n' > "$BODY_MID"
run_script test_label_relatedmid "plan=$PLAN" "body=$BODY_MID" >/dev/null 2>"$SHIM/stderr" || fail "related-mid path: script exited non-zero: $(cat "$SHIM/stderr")"
plan_line_no=$(grep -n -F -- "- Plan: $PLAN" "$SHIM/serena.content" | cut -d: -f1)
next_line_no=$(grep -n '^## Next' "$SHIM/serena.content" | cut -d: -f1)
[ -n "$plan_line_no" ] && [ -n "$next_line_no" ] && [ "$plan_line_no" -lt "$next_line_no" ] || fail "plan line must be filed under Related, not after the last section: $(cat "$SHIM/serena.content")"
[ "$(grep -c '^## Related' "$SHIM/serena.content")" = 1 ] || fail "related-mid: Related heading must appear exactly once"

reset_logs
run_script test_label_missingbody "plan=$PLAN" "body=$SHIM/does-not-exist.md" >/dev/null 2>"$SHIM/stderr" && fail "missing body file must make the script exit non-zero"
grep -q 'body file not found' "$SHIM/stderr" || fail "missing body file must be reported: $(cat "$SHIM/stderr")"
[ ! -e "$SHIM/serena.content" ] || fail "missing body file must not write to Serena"
[ ! -e "$SHIM/bm.content" ] || fail "missing body file must not write to Basic-Memory"

reset_logs
run_script test_label_emptybody "plan=$PLAN" "body=" >/dev/null 2>"$SHIM/stderr" && fail "empty body= value must make the script exit non-zero"
grep -q 'body file not found' "$SHIM/stderr" || fail "empty body= value must be reported: $(cat "$SHIM/stderr")"
[ ! -e "$SHIM/serena.content" ] || fail "empty body= value must not write to Serena"

reset_logs
printf '\n  \n' > "$SHIM/blank-body.md"
run_script test_label_blankbody "plan=$PLAN" "body=$SHIM/blank-body.md" >/dev/null 2>"$SHIM/stderr" && fail "blank body file must make the script exit non-zero"
grep -q 'body file is empty' "$SHIM/stderr" || fail "blank body file must be reported: $(cat "$SHIM/stderr")"
[ ! -e "$SHIM/serena.content" ] || fail "blank body file must not write to Serena"

reset_logs
run_script test_label_noplan "body=$BODY" >/dev/null 2>"$SHIM/stderr" || fail "no-plan path: script exited non-zero: $(cat "$SHIM/stderr")"
grep -q -- '^- Plan:' "$SHIM/serena.content" && fail "without plan= no Plan line may be emitted: $(cat "$SHIM/serena.content")"
grep -q '^\*\*Plan\*\*' "$SHIM/serena.content" && fail "without plan= the header must not carry an empty Plan line"
grep -q 'sibling_memory_name' "$SHIM/serena.content" || fail "no-plan path must still carry the body"

reset_logs
DONE_PLAN="$SHIM/all-done.md"
printf 'no heading\n- [x] everything done\n' > "$DONE_PLAN"
run_script test_label_donefallback "plan=$DONE_PLAN" >/dev/null 2>"$SHIM/stderr" || fail "fallback with no heading and no pending items must still succeed: $(cat "$SHIM/stderr")"
grep -q 'No session body was supplied' "$SHIM/serena.content" || fail "completed-plan fallback must carry the status sentence"
grep -q '^## Pending' "$SHIM/serena.content" && fail "completed plan must not emit a Pending section"

reset_logs
run_script test_label_missingplan "plan=$SHIM/missing-plan.md" "body=$BODY" >/dev/null 2>"$SHIM/stderr" || fail "missing plan= must not be fatal: $(cat "$SHIM/stderr")"
grep -q 'plan file not found' "$SHIM/stderr" || fail "missing plan= must be reported on stderr: $(cat "$SHIM/stderr")"

reset_logs
mkdir -p "$SHIM/body-dir"
run_script test_label_bodydir "plan=$PLAN" "body=$SHIM/body-dir" >/dev/null 2>"$SHIM/stderr" && fail "a directory passed as body= must fail"
grep -q 'not found or unreadable' "$SHIM/stderr" || fail "directory body= must be reported as not a readable file: $(cat "$SHIM/stderr")"

reset_logs
printf '## Related Work\n- other\n' > "$SHIM/body-related-work.md"
run_script test_label_relatedwork "plan=$PLAN" "body=$SHIM/body-related-work.md" >/dev/null 2>"$SHIM/stderr" || fail "Related Work body: script exited non-zero: $(cat "$SHIM/stderr")"
[ "$(grep -c '^## Related$' "$SHIM/serena.content")" = 1 ] || fail "a heading that merely starts with Related must not absorb the Plan line: $(cat "$SHIM/serena.content")"

reset_logs
CTX_HOME="$SHIM/ctx-home"
mkdir -p "$CTX_HOME/plans"
CTX_LIB="$HERE/../../../smith-ctx-claude/scripts/lib-context.sh"
STALE_KEY=$(cd "$SHIM" && CLAUDE_CONFIG_DIR="$CTX_HOME" _SMITH_PPID=12345 bash -c "source '$CTX_LIB'; session_key")
printf 'line1\nline2\nline3\nline4\n\n' > "$CTX_HOME/plans/.plan-state-${STALE_KEY}"
(cd "$SHIM" && CLAUDE_CONFIG_DIR="$CTX_HOME" _SMITH_PPID=12345 bash "$SCRIPT" test_label_staleplanstate "body=$BODY") >/dev/null 2>"$SHIM/stderr" || fail "a plan-state file with an empty plan-path line must not silently abort the checkpoint before either backend is touched: $(cat "$SHIM/stderr")"
[ -s "$SHIM/serena.content" ] || fail "a stale plan-state file must not prevent the Serena write"

reset_logs
ACTIVE_PLAN="$SHIM/active-plan.md"
printf '# Auto-detected active plan\n\n- [ ] pending item\n' > "$ACTIVE_PLAN"
ACTIVE_KEY=$(cd "$SHIM" && CLAUDE_CONFIG_DIR="$CTX_HOME" _SMITH_PPID=54321 bash -c "source '$CTX_LIB'; session_key")
printf 'line1\nline2\nline3\nline4\n%s\n' "$ACTIVE_PLAN" > "$CTX_HOME/plans/.plan-state-${ACTIVE_KEY}"
(cd "$SHIM" && CLAUDE_CONFIG_DIR="$CTX_HOME" _SMITH_PPID=54321 bash "$SCRIPT" test_label_autoplan "body=$BODY") >/dev/null 2>"$SHIM/stderr" || fail "auto-detected active plan: script exited non-zero: $(cat "$SHIM/stderr")"
grep -qF -- "**Plan**: \`$ACTIVE_PLAN\`" "$SHIM/serena.content" || fail "a plan auto-detected from the ctx-claude plan-state file must be threaded into the entry: $(cat "$SHIM/serena.content")"
grep -qF -- "- Plan: $ACTIVE_PLAN" "$SHIM/serena.content" || fail "an auto-detected plan must also appear under Related: $(cat "$SHIM/serena.content")"

reset_logs
(cd "$SHIM" && env -u _SMITH_PPID -u CLAUDE_PID CLAUDE_CONFIG_DIR="$CTX_HOME" bash "$SCRIPT" test_label_nopid "body=$BODY") >/dev/null 2>"$SHIM/stderr" || fail "no process id: script exited non-zero: $(cat "$SHIM/stderr")"
grep -qF -- "$ACTIVE_PLAN" "$SHIM/serena.content" && fail "without a process id the plan-state file must not be read: $(cat "$SHIM/serena.content")"

reset_logs
(cd "$SHIM" && env -u _SMITH_PPID CLAUDE_PID=54321 CLAUDE_CONFIG_DIR="$CTX_HOME" bash "$SCRIPT" test_label_claudepid "body=$BODY") >/dev/null 2>"$SHIM/stderr" || fail "CLAUDE_PID: script exited non-zero: $(cat "$SHIM/stderr")"
grep -qF -- "**Plan**: \`$ACTIVE_PLAN\`" "$SHIM/serena.content" || fail "the plan of the process CLAUDE_PID names must be threaded into the entry: $(cat "$SHIM/serena.content")"

reset_logs
TREE_NOFLAG="$SHIM/tree-noflag"
make_fake_repo_root "$TREE_NOFLAG"
out=$(run_script_from_tree "$TREE_NOFLAG" test_label_noreloadscript "plan=$PLAN" "body=$BODY") || fail "checkpoint must still succeed when no smith-ctx-claude sibling is present"
echo "$out" | grep -q 'Auto-reload: unavailable' || fail "missing reload-flag script must report Auto-reload: unavailable: $out"
[ -s "$SHIM/serena.content" ] || fail "missing reload-flag script must not block the Serena write"

reset_logs
TREE_NOTEXEC="$SHIM/tree-notexec"
make_fake_repo_root "$TREE_NOTEXEC"
install_reload_sibling "$TREE_NOTEXEC" non-executable <<'EOF'
#!/bin/sh
exit 0
EOF
out=$(run_script_from_tree "$TREE_NOTEXEC" test_label_noreloadexec "plan=$PLAN" "body=$BODY" 2>"$SHIM/stderr") || fail "a non-executable reload-flag script must not fail the checkpoint: $(cat "$SHIM/stderr")"
echo "$out" | grep -q 'Auto-reload: flag write failed' || fail "a non-executable reload-flag script must not be reported as merely unavailable: $out"
grep -q 'not executable' "$SHIM/stderr" || fail "a non-executable reload-flag script must be reported on stderr: $(cat "$SHIM/stderr")"
[ -s "$SHIM/serena.content" ] || fail "a non-executable reload-flag script must not block the Serena write"

reset_logs
TREE_SCRIPTS_DIR_ONLY="$SHIM/tree-scripts-dir-only"
make_fake_repo_root "$TREE_SCRIPTS_DIR_ONLY"
mkdir -p "$TREE_SCRIPTS_DIR_ONLY/smith-ctx-claude/scripts"
out=$(run_script_from_tree "$TREE_SCRIPTS_DIR_ONLY" test_label_scriptsdironly "plan=$PLAN" "body=$BODY") || fail "a smith-ctx-claude/scripts directory with no write-reload-flag.sh in it must not fail the checkpoint"
echo "$out" | grep -q 'Auto-reload: unavailable' || fail "a resolved-but-missing reload-flag script must report Auto-reload: unavailable: $out"
[ -s "$SHIM/serena.content" ] || fail "a resolved-but-missing reload-flag script must not block the Serena write"

reset_logs
TREE_WRITTEN="$SHIM/tree-written"
make_fake_repo_root "$TREE_WRITTEN"
install_reload_sibling "$TREE_WRITTEN" <<'EOF'
#!/bin/sh
printf '%s\n' "$1" > "$RELOAD_FLAG_LOG"
echo "Wrote reload flag: fake"
exit 0
EOF
RELOAD_FLAG_LOG="$SHIM/reload-flag.log"
export RELOAD_FLAG_LOG
out=$(run_script_from_tree "$TREE_WRITTEN" test_label_written "plan=$PLAN" "body=$BODY") || fail "checkpoint must succeed when the reload-flag sibling succeeds"
echo "$out" | grep -q 'Auto-reload: flag written' || fail "a successful reload-flag write must report Auto-reload: flag written: $out"
[ -f "$RELOAD_FLAG_LOG" ] || fail "the reload-flag sibling script must actually be invoked"
grep -q '^test_label_written$' "$RELOAD_FLAG_LOG" || fail "the reload-flag sibling must be called with the checkpoint label: $(cat "$RELOAD_FLAG_LOG" 2>/dev/null)"
reset_logs
label="test_label_brand_new"
out=$( run_script_from_tree "$TREE_WRITTEN" "$label" "plan=$PLAN" "body=$BODY" 2>"$SHIM/stderr" ) || fail "brand-new label: a Basic-Memory 'Note not found' read must start a new note, not fail the checkpoint: $(cat "$SHIM/stderr")"
grep -q 'rolling Serena back' "$SHIM/stderr" && fail "brand-new label: Serena must not be rolled back: $(cat "$SHIM/stderr")"
[ "$(grep -cE '^## [0-9]{4}-' "$SHIM/serena.content")" = 1 ] || fail "brand-new label: Serena must hold exactly one entry: $(cat "$SHIM/serena.content")"
cmp -s "$SHIM/serena.content" "$SHIM/bm.content" || fail "brand-new label: both backends must hold the same single entry"
grep -q "^${label}\$" "$RELOAD_FLAG_LOG" 2>/dev/null || fail "brand-new label: the reload flag must be written: $out"
unset RELOAD_FLAG_LOG

reset_logs
(BM_READ_MISSING=project run_script test_label_bm_noproject "body=$BODY") >/dev/null 2>"$SHIM/stderr" && fail "missing project: a Basic-Memory read error other than a missing note must fail the checkpoint"
grep -qF "Project not found" "$SHIM/stderr" || fail "missing project: the read error must be reported: $(cat "$SHIM/stderr")"
grep -q 'rolling Serena back' "$SHIM/stderr" || fail "missing project: Serena must be rolled back: $(cat "$SHIM/stderr")"
[ -e "$SHIM/bm.argv" ] && fail "missing project: no Basic-Memory write may run after a failed read: $(cat "$SHIM/bm.argv")"

reset_logs
(BM_READ_MISSING=json-other run_script test_label_bm_jsonerror "body=$BODY") >/dev/null 2>"$SHIM/stderr" && fail "structured read error: a JSON error other than NOT_FOUND must fail the checkpoint, not start a new note"
grep -qF "INTERNAL_ERROR" "$SHIM/stderr" || fail "structured read error: the read error must be reported: $(cat "$SHIM/stderr")"
grep -q 'rolling Serena back' "$SHIM/stderr" || fail "structured read error: Serena must be rolled back: $(cat "$SHIM/stderr")"
[ -e "$SHIM/bm.argv" ] && fail "structured read error: no Basic-Memory write may run, or --overwrite would replace the note's history: $(cat "$SHIM/bm.argv")"

reset_logs
TREE_SUPERSEDE="$SHIM/tree-supersede"
make_fake_repo_root "$TREE_SUPERSEDE"
install_reload_sibling "$TREE_SUPERSEDE" <<'EOF'
#!/bin/sh
flag="$SUPERSEDE_DIR/.pending-memory-restore-new-$$"
printf '%s\n%s\n%s\n%s\n%s\n' "sess" "now" "$PWD" "$1" "$SUPERSEDE_KEY" > "$flag"
echo "Wrote reload flag: $flag"
exit 0
EOF
export SUPERSEDE_DIR SUPERSEDE_KEY
seed_supersede_flags() {
  SUPERSEDE_DIR="$(scratch_folder)" || fail "mktemp -d did not create a fresh supersede folder"
  printf '%s\n%s\n%s\n%s\n%s\n' "sess" "old" "$SHIM" test_label_supersede "$1" > "$SUPERSEDE_DIR/.pending-memory-restore-same"
  printf '%s\n%s\n%s\n%s\n%s\n' "sess" "old" "$SHIM" test_label_other "$1" > "$SUPERSEDE_DIR/.pending-memory-restore-otherlabel"
  printf '%s\n%s\n%s\n%s\n%s\n' "sess" "old" "$SHIM" test_label_supersede "key-other" > "$SUPERSEDE_DIR/.pending-memory-restore-othersession"
  printf '%s\n%s\n%s\n%s\n%s\n' "sess" "old" "$SHIM/elsewhere" test_label_supersede "$1" > "$SUPERSEDE_DIR/.pending-memory-restore-otherdir"
}
SUPERSEDE_KEY="key-a"
seed_supersede_flags "$SUPERSEDE_KEY"
out=$(run_script_from_tree "$TREE_SUPERSEDE" test_label_supersede "plan=$PLAN" "body=$BODY") || fail "supersede: checkpoint must succeed"
[ ! -e "$SUPERSEDE_DIR/.pending-memory-restore-same" ] || fail "supersede: an earlier flag with the same cwd, label and session key must be removed"
for kept in otherlabel othersession otherdir; do
  [ -f "$SUPERSEDE_DIR/.pending-memory-restore-$kept" ] || fail "supersede: the $kept flag must be kept"
done
[ "$(ls -A "$SUPERSEDE_DIR" | wc -l | tr -d ' ')" = 4 ] || fail "supersede: the new flag and the three other flags must remain: $(ls -A "$SUPERSEDE_DIR")"
echo "$out" | grep -qF -- '- Superseded reload flags: 1 earlier flag(s)' || fail "supersede: the summary must report one superseded flag: $out"
SUPERSEDE_KEY=""
seed_supersede_flags "$SUPERSEDE_KEY"
out=$(run_script_from_tree "$TREE_SUPERSEDE" test_label_supersede "plan=$PLAN" "body=$BODY") || fail "supersede-keyless: checkpoint must succeed"
[ -f "$SUPERSEDE_DIR/.pending-memory-restore-same" ] || fail "supersede-keyless: a flag without a session key must supersede nothing"
echo "$out" | grep -qF -- 'Superseded reload flags' && fail "supersede-keyless: nothing superseded must print no superseded line: $out"
unset SUPERSEDE_DIR SUPERSEDE_KEY

reset_logs
TREE_FAILED="$SHIM/tree-failed"
make_fake_repo_root "$TREE_FAILED"
install_reload_sibling "$TREE_FAILED" <<'EOF'
#!/bin/sh
echo "cannot write reload flag: disk full" >&2
exit 1
EOF
out=$(run_script_from_tree "$TREE_FAILED" test_label_reloadfail "plan=$PLAN" "body=$BODY" 2>"$SHIM/stderr") || fail "a failing reload-flag write must not fail the checkpoint: $(cat "$SHIM/stderr")"
echo "$out" | grep -q 'Auto-reload: flag write failed' || fail "a failed reload-flag write must report Auto-reload: flag write failed: $out"
grep -q 'reload-flag write failed' "$SHIM/stderr" || fail "a failed reload-flag write must be reported on stderr: $(cat "$SHIM/stderr")"
[ -s "$SHIM/serena.content" ] || fail "a failed reload-flag write must not block the Serena write"

make_repo_with_worktree() {
  repo="$1"
  git init -q "$repo" && (cd "$repo" && git -c user.email=t@t -c user.name=t commit -q --allow-empty -m init)
  git -C "$repo" worktree add -q "$repo/.claude/worktrees/wt" -b wt
}

set_primary_project() {
  mkdir -p "$1/.claude"
  printf '{"basicMemory": {"primaryProject": "%s"}}\n' "$3" > "$1/.claude/$2"
}

run_script_in() {
  dir="$1"; shift
  (cd "$dir" && bash "$SCRIPT" "$@")
}

assert_no_backend_argv() {
  for f in serena_read.argv serena.argv bm_read.argv bm.argv; do
    [ ! -e "$SHIM/$f" ] || fail "$1: $f exists, a backend was called before the guard: $(cat "$SHIM/$f")"
  done
}

reset_logs
R1="$SHIM/repo-t1"
make_repo_with_worktree "$R1"
( export BASIC_MEMORY_CONFIG_DIR=/x; run_script_in "$R1" test_label_retiredvar "body=$BODY" >/dev/null 2>"$SHIM/stderr" ) && fail "T1: a retired BASIC_MEMORY_CONFIG_DIR must make the script exit non-zero"
grep -qF -- 'BASIC_MEMORY_CONFIG_DIR=/x' "$SHIM/stderr" || fail "T1: stderr must name the variable and its value: $(cat "$SHIM/stderr")"
grep -q 'settings.local.json' "$SHIM/stderr" && grep -q 'launcher' "$SHIM/stderr" && grep -q 'daemon' "$SHIM/stderr" && grep -q 'shell' "$SHIM/stderr" || fail "T1: stderr must name the four possible sources: $(cat "$SHIM/stderr")"
assert_no_backend_argv "T1"
( export BASIC_MEMORY_HOME=/y; run_script_in "$R1" test_label_retiredhome "body=$BODY" >/dev/null 2>"$SHIM/stderr" ) && fail "T1: a retired BASIC_MEMORY_HOME must make the script exit non-zero"
grep -qF -- 'BASIC_MEMORY_HOME=/y' "$SHIM/stderr" || fail "T1: stderr must name BASIC_MEMORY_HOME: $(cat "$SHIM/stderr")"
assert_no_backend_argv "T1 (HOME)"

reset_logs
set_primary_project "$R1" settings.local.json alpha
( export BASIC_MEMORY_MCP_PROJECT=locked; run_script_in "$R1" test_label_lockconflict "body=$BODY" >/dev/null 2>"$SHIM/stderr" ) && fail "T2: an environment lock that differs from primaryProject must make the script exit non-zero"
grep -qF -- 'BASIC_MEMORY_MCP_PROJECT=locked' "$SHIM/stderr" || fail "T2: stderr must name the lock: $(cat "$SHIM/stderr")"
grep -qF -- 'primaryProject alpha' "$SHIM/stderr" || fail "T2: stderr must name the conflicting primaryProject: $(cat "$SHIM/stderr")"
assert_no_backend_argv "T2"

reset_logs
R3="$SHIM/repo-t3"
make_repo_with_worktree "$R3"
out=$( export BASIC_MEMORY_MCP_PROJECT=locked; run_script_in "$R3" test_label_lockonly "body=$BODY" 2>"$SHIM/stderr" ) || fail "T3: a lock without primaryProject must succeed: $(cat "$SHIM/stderr")"
grep -q -- '--project' "$SHIM/bm.argv" && fail "T3: no --project may be passed when the environment lock decides: $(cat "$SHIM/bm.argv")"
echo "$out" | grep -qF -- 'project: locked (locked by BASIC_MEMORY_MCP_PROJECT)' || fail "T3: reload block must report the lock: $out"

reset_logs
set_primary_project "$R1" settings.json other
run_script_in "$R1" test_label_projectlocal "body=$BODY" >/dev/null 2>"$SHIM/stderr" || fail "T4: script exited non-zero: $(cat "$SHIM/stderr")"
grep -q -- '--project alpha' "$SHIM/bm_read.argv" || fail "T4: read must carry --project from settings.local.json: $(cat "$SHIM/bm_read.argv")"
grep -q -- '--project alpha' "$SHIM/bm.argv" || fail "T4: write must carry --project from settings.local.json: $(cat "$SHIM/bm.argv")"
grep -q -- '--project other' "$SHIM/bm.argv" && fail "T4: settings.local.json must win over settings.json: $(cat "$SHIM/bm.argv")"
reset_logs
out=$(run_script_in "$R3" test_label_projectdefault "body=$BODY" 2>"$SHIM/stderr") || fail "T4: default-project script exited non-zero: $(cat "$SHIM/stderr")"
grep -q -- '--project' "$SHIM/bm.argv" && fail "T4: without primaryProject no --project may be passed: $(cat "$SHIM/bm.argv")"
echo "$out" | grep -qF -- 'project: (default)' || fail "T4: reload block must say the default project is used: $out"
echo "$out" | grep -qF -- 'folder: projects/repo-t3' || fail "T4: reload block must name the folder: $out"
reset_logs
R4="$SHIM/repo-t4"
make_repo_with_worktree "$R4"
set_primary_project "$R4" settings.json shared
run_script_in "$R4" test_label_projectshared "body=$BODY" >/dev/null 2>"$SHIM/stderr" || fail "T4: settings.json-only run exited non-zero: $(cat "$SHIM/stderr")"
grep -q -- '--project shared' "$SHIM/bm.argv" || fail "T4: settings.json must be read when settings.local.json has no primaryProject: $(cat "$SHIM/bm.argv")"
reset_logs
printf '{"basicMemory": {"primaryProject": "broken"' > "$R4/.claude/settings.local.json"
run_script_in "$R4" test_label_brokensettings "body=$BODY" >/dev/null 2>"$SHIM/stderr" && fail "T4: a malformed settings.local.json must make the script exit non-zero, not fall back"
grep -q 'cannot read basicMemory.primaryProject' "$SHIM/stderr" || fail "T4: malformed settings must be reported with the file: $(cat "$SHIM/stderr")"
assert_no_backend_argv "T4 (malformed)"
reset_logs
printf '{"basicMemory": {"primaryProject": 42}}\n' > "$R4/.claude/settings.local.json"
run_script_in "$R4" test_label_nonstringproject "body=$BODY" >/dev/null 2>"$SHIM/stderr" && fail "T4: a non-string primaryProject must make the script exit non-zero"
grep -q 'must be a string' "$SHIM/stderr" || fail "T4: non-string primaryProject must be reported: $(cat "$SHIM/stderr")"
reset_logs
printf '{"basicMemory": {"primaryProject": false}}\n' > "$R4/.claude/settings.local.json"
run_script_in "$R4" test_label_falseproject "body=$BODY" >/dev/null 2>"$SHIM/stderr" && fail "T4: a boolean primaryProject must make the script exit non-zero"
grep -q 'must be a string' "$SHIM/stderr" || fail "T4: boolean primaryProject must be reported: $(cat "$SHIM/stderr")"
reset_logs
printf '{"basicMemory": {"primaryProject": null}}\n' > "$R4/.claude/settings.local.json"
run_script_in "$R4" test_label_nullproject "body=$BODY" >/dev/null 2>"$SHIM/stderr" || fail "T4: a null primaryProject must count as unset and fall through to settings.json: $(cat "$SHIM/stderr")"
grep -q -- '--project shared' "$SHIM/bm.argv" || fail "T4: null primaryProject must fall through to settings.json: $(cat "$SHIM/bm.argv")"

reset_logs
W1="$R1/.claude/worktrees/wt"
P1="$(cd "$R1" && pwd -P)"
run_script_in "$W1" test_label_wtheader "body=$BODY" >/dev/null 2>"$SHIM/stderr" || fail "T5: worktree run exited non-zero: $(cat "$SHIM/stderr")"
grep -q '^\*\*Git\*\*: wt @ ' "$SHIM/serena.content" || fail "T5: header must carry the Git line: $(cat "$SHIM/serena.content")"
grep -qF -- "**Worktree**: \`$P1/.claude/worktrees/wt\`" "$SHIM/serena.content" || fail "T5: header must name the worktree: $(cat "$SHIM/serena.content")"
grep -qF -- '**Branch**: wt' "$SHIM/serena.content" || fail "T5: header must name the branch"
grep -qF -- "**Primary**: \`$P1\`" "$SHIM/serena.content" || fail "T5: header must name the primary checkout"
grep -qF -- "**Resume**: EnterWorktree path=$P1/.claude/worktrees/wt before any file edit" "$SHIM/serena.content" || fail "T5: header must carry the resume instruction: $(cat "$SHIM/serena.content")"
grep -qF -- "serena memories write test_label_wtheader $P1 --content" "$SHIM/serena.argv" || fail "T5: Serena project must stay the primary checkout: $(cat "$SHIM/serena.argv")"
reset_logs
run_script_in "$R1" test_label_plainheader "body=$BODY" >/dev/null 2>"$SHIM/stderr" || fail "T5: plain-repo run exited non-zero: $(cat "$SHIM/stderr")"
grep -q '^\*\*Git\*\*: ' "$SHIM/serena.content" || fail "T5: plain repo header must carry the Git line"
grep -q '^\*\*Worktree\*\*' "$SHIM/serena.content" && fail "T5: plain repo header must not carry worktree lines"
grep -q '^\*\*Resume\*\*' "$SHIM/serena.content" && fail "T5: plain repo header must not carry a Resume line"
[ "$(grep -c '^\*\*Git\*\*' "$SHIM/serena.content")" = 1 ] || fail "T5: Git line must appear exactly once: $(cat "$SHIM/serena.content")"

reset_logs
mkdir -p "$W1/.serena/memories" "$P1/.serena/memories"
printf 'project: yml\n' > "$W1/.serena/project.yml"
printf 'project: yml\n' > "$P1/.serena/project.yml"
printf 'memory a\n' > "$W1/.serena/memories/a.md"
printf 'memory b\n' > "$W1/.serena/memories/b.md"
printf 'memory c from worktree\n' > "$W1/.serena/memories/c.md"
printf 'memory b\n' > "$P1/.serena/memories/b.md"
printf 'memory c from primary\n' > "$P1/.serena/memories/c.md"
printf 'not markdown\n' > "$W1/.serena/memories/notes.txt"
out=$(run_script_in "$W1" test_label_relocate "body=$BODY" 2>"$SHIM/stderr") || fail "T6: relocation run exited non-zero: $(cat "$SHIM/stderr")"
[ "$(cat "$P1/.serena/memories/a.md")" = "memory a" ] || fail "T6: a.md must be moved to the primary checkout"
[ "$(cat "$P1/.serena/memories/b.md")" = "memory b" ] || fail "T6: identical b.md in primary must be untouched"
[ "$(cat "$P1/.serena/memories/c.md")" = "memory c from primary" ] || fail "T6: differing c.md in primary must never be overwritten"
[ "$(cat "$P1/.serena/memories/c__from_worktree_wt.md")" = "memory c from worktree" ] || fail "T6: differing worktree c.md must be kept under a worktree-suffixed name"
for m in a b c; do [ ! -e "$W1/.serena/memories/$m.md" ] || fail "T6: $m.md must no longer exist in the worktree"; done
[ -f "$W1/.serena/project.yml" ] || fail "T6: worktree project.yml must be left intact"
[ -f "$W1/.serena/memories/notes.txt" ] || fail "T6: non-markdown files must be left alone"
[ "$(grep -c 'worktree memory' "$SHIM/stderr")" = 3 ] || fail "T6: stderr must report one line per relocated file: $(cat "$SHIM/stderr")"
grep -qF 'Moved aside duplicate worktree memory: b.md' "$SHIM/stderr" || fail "T6: an identical copy is moved aside, and stderr must say so: $(cat "$SHIM/stderr")"
grep -q 'Removed duplicate' "$SHIM/stderr" && fail "T6: stderr must not call a move a removal: $(cat "$SHIM/stderr")"
echo "$out" | grep -qF -- 'Relocated worktree memories: moved 1, set aside 1, renamed 1' || fail "T6: reload block must report the relocation counts: $out"
mv "$W1/.serena/project.yml" "$W1/.serena/memories/notes.txt" "$(scratch_folder)" || fail "T6: the worktree's project.yml and notes.txt could not be moved away"
reset_logs
printf 'memory c from worktree, second round\n' > "$W1/.serena/memories/c.md"
run_script_in "$W1" test_label_relocateagain "body=$BODY" >/dev/null 2>"$SHIM/stderr" || fail "T6: second relocation run exited non-zero: $(cat "$SHIM/stderr")"
[ "$(cat "$P1/.serena/memories/c__from_worktree_wt.md")" = "memory c from worktree" ] || fail "T6: an earlier relocated copy must never be overwritten"
[ "$(cat "$P1/.serena/memories/c__from_worktree_wt_2.md")" = "memory c from worktree, second round" ] || fail "T6: a second differing copy must get an unused numbered name: $(ls "$P1/.serena/memories")"
reset_logs
R6="$SHIM/repo-t6"
make_repo_with_worktree "$R6"
W6="$R6/.claude/worktrees/wt"
mkdir -p "$W6/.serena/memories"
printf 'stranded\n' > "$W6/.serena/memories/s.md"
run_script_in "$W6" test_label_noprimaryserena "body=$BODY" >/dev/null 2>"$SHIM/stderr" || fail "T6: run without a primary Serena project exited non-zero: $(cat "$SHIM/stderr")"
[ -f "$W6/.serena/memories/s.md" ] || fail "T6: without a primary .serena/memories the worktree memory must stay in place"
grep -q 'is not a Serena project; 1 worktree memor' "$SHIM/stderr" || fail "T6: missing primary Serena project must be warned: $(cat "$SHIM/stderr")"
reset_logs
mkdir -p "$R6/.serena"
printf 'project: yml\n' > "$R6/.serena/project.yml"
run_script_in "$W6" test_label_freshprimaryserena "body=$BODY" >/dev/null 2>"$SHIM/stderr" || fail "T6: run with a primary Serena project lacking memories/ exited non-zero: $(cat "$SHIM/stderr")"
[ "$(cat "$R6/.serena/memories/s.md")" = "stranded" ] || fail "T6: a primary Serena project without memories/ must get the directory created and the memory moved in: $(cat "$SHIM/stderr")"
[ ! -e "$W6/.serena/memories/s.md" ] || fail "T6: the worktree copy must be gone after relocation into a fresh memories/ directory"

reset_logs
R6M="$SHIM/repo-t6-no-temp-folder"
make_repo_with_worktree "$R6M"
W6M="$R6M/.claude/worktrees/wt"
mkdir -p "$W6M/.serena/memories" "$R6M/.serena/memories" "$SHIM/no-temp-folder"
printf 'project: yml\n' > "$R6M/.serena/project.yml"
printf 'same\n' > "$W6M/.serena/memories/dup.md"
printf 'same\n' > "$R6M/.serena/memories/dup.md"
printf '#!/bin/sh\n[ "$1" = "-d" ] && exit 1\nexec %s "$@"\n' "$(command -v mktemp)" > "$SHIM/no-temp-folder/mktemp"
chmod +x "$SHIM/no-temp-folder/mktemp"
status=0
(cd "$W6M" && PATH="$SHIM/no-temp-folder:$PATH" bash "$SCRIPT" test_label_notempfolder "body=$BODY") >/dev/null 2>"$SHIM/stderr" || status=$?
[ "$status" = 1 ] || fail "T6 (no temp folder): the run must exit 1 when an identical copy cannot be moved aside, got $status: $(cat "$SHIM/stderr")"
grep -qF 'Error: could not move aside the identical worktree memory' "$SHIM/stderr" || fail "T6 (no temp folder): the error must name the move, not only mktemp's: $(cat "$SHIM/stderr")"
grep -qF 'no backend was written' "$SHIM/stderr" || fail "T6 (no temp folder): the error must say no backend was written: $(cat "$SHIM/stderr")"
[ "$(cat "$W6M/.serena/memories/dup.md")" = same ] || fail "T6 (no temp folder): the worktree copy must stay where it is"
assert_no_backend_argv "T6 (no temp folder)"

assert_linked_memories_untouched() {
  scenario="$1"; primary="$2"; output="$3"
  [ "$(cat "$primary/.serena/memories/keep.md" 2>/dev/null)" = "memory keep" ] || fail "T6 ($scenario): keep.md in the primary checkout must survive: $(cat "$SHIM/stderr")"
  [ "$(cat "$primary/.serena/memories/other.md" 2>/dev/null)" = "memory other" ] || fail "T6 ($scenario): other.md in the primary checkout must survive: $(cat "$SHIM/stderr")"
  grep -q 'worktree memory' "$SHIM/stderr" && fail "T6 ($scenario): no memory may be reported as relocated: $(cat "$SHIM/stderr")"
  echo "$output" | grep -q 'Relocated worktree memories' && fail "T6 ($scenario): reload block must not report a relocation: $output"
  return 0
}

make_primary_serena_project() {
  mkdir -p "$1/.serena/memories"
  printf 'project: yml\n' > "$1/.serena/project.yml"
  printf 'memory keep\n' > "$1/.serena/memories/keep.md"
  printf 'memory other\n' > "$1/.serena/memories/other.md"
}

reset_logs
R6A="$SHIM/repo-t6-linked-memories"
make_repo_with_worktree "$R6A"
W6A="$R6A/.claude/worktrees/wt"
make_primary_serena_project "$R6A"
mkdir -p "$W6A/.serena"
ln -s "$R6A/.serena/memories" "$W6A/.serena/memories"
out=$(run_script_in "$W6A" test_label_linkedmemories "body=$BODY" 2>"$SHIM/stderr") || fail "T6 (linked memories): run exited non-zero: $(cat "$SHIM/stderr")"
assert_linked_memories_untouched "linked memories" "$R6A" "$out"
grep -q 'not relocated' "$SHIM/stderr" && fail "T6 (linked memories): a shared memories directory must not be warned about: $(cat "$SHIM/stderr")"
[ -L "$W6A/.serena/memories" ] || fail "T6 (linked memories): the worktree link must be left in place"

reset_logs
R6B="$SHIM/repo-t6-linked-serena"
make_repo_with_worktree "$R6B"
W6B="$R6B/.claude/worktrees/wt"
make_primary_serena_project "$R6B"
ln -s "$R6B/.serena" "$W6B/.serena"
out=$(run_script_in "$W6B" test_label_linkedserena "body=$BODY" 2>"$SHIM/stderr") || fail "T6 (linked .serena): run exited non-zero: $(cat "$SHIM/stderr")"
assert_linked_memories_untouched "linked .serena" "$R6B" "$out"
grep -q 'not relocated' "$SHIM/stderr" && fail "T6 (linked .serena): a shared memories directory must not be warned about: $(cat "$SHIM/stderr")"
[ -L "$W6B/.serena" ] || fail "T6 (linked .serena): the worktree link must be left in place"

assert_external_memories_untouched() {
  scenario="$1"; primary="$2"; external="$3"; output="$4"; worktree="$5"
  assert_linked_memories_untouched "$scenario" "$primary" "$output"
  [ "$(cat "$external/memories/ext.md" 2>/dev/null)" = "memory external" ] || fail "T6 ($scenario): ext.md must stay in the directory the link resolves to: $(cat "$SHIM/stderr")"
  [ ! -e "$primary/.serena/memories/ext.md" ] || fail "T6 ($scenario): a memory from a linked directory must not be moved into the primary checkout"
  external_physical="$(cd "$external/memories" && pwd -P)"
  worktree_physical="$(cd "$worktree" && pwd -P)"
  grep -qF -- "Warning: $worktree_physical/.serena/memories resolves to $external_physical, which is not the memories directory of worktree $worktree_physical; 1 memories left in place, not relocated" "$SHIM/stderr" || fail "T6 ($scenario): the warning must name the resolved directory and the worktree: $(cat "$SHIM/stderr")"
  [ -s "$SHIM/serena.content" ] || fail "T6 ($scenario): the Serena checkpoint must still be written"
  [ -s "$SHIM/bm.content" ] || fail "T6 ($scenario): the Basic-Memory checkpoint must still be written"
}

assert_relocation_refused() {
  scenario="$1"; worktree="$2"
  grep -q 'worktree memories left in place.*no backend was written' "$SHIM/stderr" || fail "T6 ($scenario): stderr must say nothing was relocated or written: $(cat "$SHIM/stderr")"
  [ "$(cat "$worktree/.serena/memories/s.md")" = "stranded" ] || fail "T6 ($scenario): the memory must stay where it was"
  assert_no_backend_argv "T6 ($scenario)"
}

make_primary_serena_project_without_memories() {
  mkdir -p "$1/.serena"
  printf 'project: yml\n' > "$1/.serena/project.yml"
}

make_external_serena_directory() {
  mkdir -p "$1/memories"
  printf 'memory external\n' > "$1/memories/ext.md"
}

make_stranded_worktree_memory() {
  mkdir -p "$1/.serena/memories"
  printf 'stranded\n' > "$1/.serena/memories/s.md"
}

reset_logs
R6C="$SHIM/repo-t6-external-memories"
make_repo_with_worktree "$R6C"
W6C="$R6C/.claude/worktrees/wt"
make_primary_serena_project "$R6C"
E6C="$SHIM/external-t6c"
make_external_serena_directory "$E6C"
mkdir -p "$W6C/.serena"
ln -s "$E6C/memories" "$W6C/.serena/memories"
out=$(run_script_in "$W6C" test_label_externalmemories "body=$BODY" 2>"$SHIM/stderr") || fail "T6 (external memories): run exited non-zero: $(cat "$SHIM/stderr")"
assert_external_memories_untouched "external memories" "$R6C" "$E6C" "$out" "$W6C"

reset_logs
R6D="$SHIM/repo-t6-external-serena"
make_repo_with_worktree "$R6D"
W6D="$R6D/.claude/worktrees/wt"
make_primary_serena_project "$R6D"
E6D="$SHIM/external-t6d"
make_external_serena_directory "$E6D"
ln -s "$E6D" "$W6D/.serena"
out=$(run_script_in "$W6D" test_label_externalserena "body=$BODY" 2>"$SHIM/stderr") || fail "T6 (external .serena): run exited non-zero: $(cat "$SHIM/stderr")"
assert_external_memories_untouched "external .serena" "$R6D" "$E6D" "$out" "$W6D"

reset_logs
R6F="$SHIM/repo-t6-sibling-prefix"
make_repo_with_worktree "$R6F"
W6F="$R6F/.claude/worktrees/wt"
make_primary_serena_project "$R6F"
E6F="$R6F/.claude/worktrees/wt-sibling"
make_external_serena_directory "$E6F"
mkdir -p "$W6F/.serena"
ln -s "$E6F/memories" "$W6F/.serena/memories"
out=$(run_script_in "$W6F" test_label_siblingprefix "body=$BODY" 2>"$SHIM/stderr") || fail "T6 (sibling prefix): run exited non-zero: $(cat "$SHIM/stderr")"
assert_external_memories_untouched "sibling prefix" "$R6F" "$E6F" "$out" "$W6F"

reset_logs
R6G="$SHIM/repo-t6-linked-inside-worktree"
make_repo_with_worktree "$R6G"
W6G="$R6G/.claude/worktrees/wt"
make_primary_serena_project "$R6G"
E6G="$W6G/docs"
make_external_serena_directory "$E6G"
mkdir -p "$W6G/.serena"
ln -s "$E6G/memories" "$W6G/.serena/memories"
out=$(run_script_in "$W6G" test_label_linkedinsideworktree "body=$BODY" 2>"$SHIM/stderr") || fail "T6 (linked inside worktree): run exited non-zero: $(cat "$SHIM/stderr")"
assert_external_memories_untouched "linked inside worktree" "$R6G" "$E6G" "$out" "$W6G"

reset_logs
R6E="$SHIM/repo-t6-dangling-primary"
make_repo_with_worktree "$R6E"
W6E="$R6E/.claude/worktrees/wt"
make_primary_serena_project_without_memories "$R6E"
ln -s "$SHIM/missing-t6e" "$R6E/.serena/memories"
make_stranded_worktree_memory "$W6E"
run_script_in "$W6E" test_label_danglingprimary "body=$BODY" >/dev/null 2>"$SHIM/stderr" && fail "T6 (dangling primary): a dangling primary memories link must make the script exit non-zero"
grep -qF -- "$SHIM/missing-t6e" "$SHIM/stderr" || fail "T6 (dangling primary): stderr must name the missing link target: $(cat "$SHIM/stderr")"
assert_relocation_refused "dangling primary" "$W6E"
[ -L "$R6E/.serena/memories" ] || fail "T6 (dangling primary): the primary link must be left for the user to repair"

reset_logs
R6H="$SHIM/repo-t6-dangling-primary-external-source"
make_repo_with_worktree "$R6H"
W6H="$R6H/.claude/worktrees/wt"
make_primary_serena_project_without_memories "$R6H"
ln -s "$SHIM/missing-t6h" "$R6H/.serena/memories"
E6H="$SHIM/external-t6h"
mkdir -p "$E6H/memories" "$W6H/.serena"
printf 'stranded\n' > "$E6H/memories/s.md"
ln -s "$E6H/memories" "$W6H/.serena/memories"
run_script_in "$W6H" test_label_danglingprimaryexternal "body=$BODY" >/dev/null 2>"$SHIM/stderr" && fail "T6 (dangling primary, external source): a dangling primary memories link must stop the run even when the worktree memories are linked elsewhere"
grep -qF -- "$SHIM/missing-t6h" "$SHIM/stderr" || fail "T6 (dangling primary, external source): stderr must name the missing link target: $(cat "$SHIM/stderr")"
assert_relocation_refused "dangling primary, external source" "$W6H"
[ -L "$R6H/.serena/memories" ] || fail "T6 (dangling primary, external source): the primary link must be left for the user to repair"

reset_logs
R6I="$SHIM/repo-t6-primary-memories-is-a-file"
make_repo_with_worktree "$R6I"
W6I="$R6I/.claude/worktrees/wt"
make_primary_serena_project_without_memories "$R6I"
printf 'not a directory\n' > "$R6I/.serena/memories"
make_stranded_worktree_memory "$W6I"
P6I="$(cd "$R6I" && pwd -P)"
run_script_in "$W6I" test_label_primarymemoriesfile "body=$BODY" >/dev/null 2>"$SHIM/stderr" && fail "T6 (primary memories is a file): a non-directory primary memories path must make the script exit non-zero"
grep -qF -- "Error: $P6I/.serena/memories exists and is not a directory" "$SHIM/stderr" || fail "T6 (primary memories is a file): stderr must say what is in the way: $(cat "$SHIM/stderr")"
assert_relocation_refused "primary memories is a file" "$W6I"

reset_logs
R6J="$SHIM/repo-t6-unwritable-primary"
make_repo_with_worktree "$R6J"
W6J="$R6J/.claude/worktrees/wt"
make_primary_serena_project_without_memories "$R6J"
make_stranded_worktree_memory "$W6J"
P6J="$(cd "$R6J" && pwd -P)"
chmod 555 "$R6J/.serena"
run_script_in "$W6J" test_label_unwritableprimary "body=$BODY" >/dev/null 2>"$SHIM/stderr"
unwritable_status=$?
chmod 755 "$R6J/.serena"
[ "$unwritable_status" -ne 0 ] || fail "T6 (unwritable primary): a memories directory that cannot be created must make the script exit non-zero"
grep -qF -- "Error: could not create $P6J/.serena/memories" "$SHIM/stderr" || fail "T6 (unwritable primary): stderr must name the directory: $(cat "$SHIM/stderr")"
assert_relocation_refused "unwritable primary" "$W6J"

reset_logs
R6K="$SHIM/repo-t6-dangling-primary-nothing-to-relocate"
make_repo_with_worktree "$R6K"
W6K="$R6K/.claude/worktrees/wt"
make_primary_serena_project_without_memories "$R6K"
ln -s "$SHIM/missing-t6k" "$R6K/.serena/memories"
mkdir -p "$W6K/.serena/memories"
out=$(run_script_in "$W6K" test_label_danglingprimarynothingtorelocate "body=$BODY" 2>"$SHIM/stderr") || fail "T6 (dangling primary, nothing to relocate): a worktree without memories must not be stopped by the primary link: $(cat "$SHIM/stderr")"
[ -s "$SHIM/serena.content" ] || fail "T6 (dangling primary, nothing to relocate): the Serena checkpoint must still be written"
[ -s "$SHIM/bm.content" ] || fail "T6 (dangling primary, nothing to relocate): the Basic-Memory checkpoint must still be written"
[ -L "$R6K/.serena/memories" ] || fail "T6 (dangling primary, nothing to relocate): the primary link must be left for the user to repair"

reset_logs
D7="$SHIM/notproj"
mkdir -p "$D7"
run_script_in "$R1" test_label_serenabad "body=$BODY" "serena=$D7" >/dev/null 2>"$SHIM/stderr" && fail "T7: serena= without .serena/project.yml must make the script exit non-zero"
grep -qF -- "Error: serena=$D7 is not a Serena project" "$SHIM/stderr" || fail "T7: bad serena= must be reported: $(cat "$SHIM/stderr")"
assert_no_backend_argv "T7"
reset_logs
run_script_in "$R1" test_label_serenaempty "body=$BODY" "serena=" >/dev/null 2>"$SHIM/stderr" && fail "T7: an empty serena= value must make the script exit non-zero"
grep -qF -- 'Error: serena= is not a Serena project' "$SHIM/stderr" || fail "T7: empty serena= must be reported: $(cat "$SHIM/stderr")"
assert_no_backend_argv "T7 (empty)"
D7OK="$SHIM/serena proj"
mkdir -p "$D7OK/.serena/memories"
printf 'project: yml\n' > "$D7OK/.serena/project.yml"
D7OK_PHYSICAL="$(cd "$D7OK" && pwd -P)"
out=$(run_script_in "$R1" test_label_serenaok "body=$BODY" "serena=$D7OK" 2>"$SHIM/stderr") || fail "T7: valid serena= exited non-zero: $(cat "$SHIM/stderr")"
grep -qF -- "serena memories write test_label_serenaok $D7OK_PHYSICAL --content" "$SHIM/serena.argv" || fail "T7: serena= must be passed as the Serena project by physical absolute path: $(cat "$SHIM/serena.argv")"
echo "$out" | grep -qF -- "- Serena: $D7OK_PHYSICAL/.serena/memories/test_label_serenaok.md" || fail "T7: reload block must name the serena= memory file: $out"

reset_logs
printf 'project: yml\n' > "$W1/.serena/project.yml"
run_script_in "$W1" test_label_diverge "body=$BODY" >/dev/null 2>"$SHIM/stderr" || fail "T8: divergence run exited non-zero: $(cat "$SHIM/stderr")"
grep -qF -- "Warning: cwd $P1/.claude/worktrees/wt is itself a Serena project; this checkpoint is written to $P1" "$SHIM/stderr" || fail "T8: divergence between cwd and the chosen Serena project must be warned: $(cat "$SHIM/stderr")"
grep -qF -- "pass serena=$P1/.claude/worktrees/wt" "$SHIM/stderr" || fail "T8: divergence warning must tell how to target the cwd project: $(cat "$SHIM/stderr")"
reset_logs
run_script_in "$W1" test_label_nodiverge "body=$BODY" "serena=$P1/.claude/worktrees/wt" >/dev/null 2>"$SHIM/stderr" || fail "T8: explicit serena= run exited non-zero: $(cat "$SHIM/stderr")"
grep -q 'is itself a Serena project' "$SHIM/stderr" && fail "T8: no divergence warning when serena= names the cwd: $(cat "$SHIM/stderr")"
mv "$W1/.serena/project.yml" "$(scratch_folder)" || fail "T8: the worktree's project.yml could not be moved away"

reset_logs
out=$(run_script_in "$W1" test_label_reloadlines "plan=$PLAN" "body=$BODY" 2>"$SHIM/stderr") || fail "T9: run exited non-zero: $(cat "$SHIM/stderr")"
echo "$out" | grep -qF -- "- Serena: $P1/.serena/memories/test_label_reloadlines.md" || fail "T9: reload block must carry the absolute Serena path: $out"
echo "$out" | grep -qF -- "- Basic-Memory: projects/repo-t1/Test_Label_Reloadlines (project: alpha, folder: projects/repo-t1)" || fail "T9: reload block must carry permalink, project and folder: $out"
echo "$out" | grep -qF -- "- Plan: $PLAN" || fail "T9: reload block must carry the plan path: $out"
echo "$out" | grep -qF -- "- Worktree: $P1/.claude/worktrees/wt (branch wt) — resume with EnterWorktree path=$P1/.claude/worktrees/wt" || fail "T9: reload block must carry the worktree line: $out"
echo "$out" | grep -q -- "- Reload flag: $CLAUDE_CONFIG_DIR/plans/.pending-memory-restore-" || fail "T9: reload block must carry the reload flag path under the isolated config dir: $out"
grep -qF -- "  Serena: $P1/.serena/memories/test_label_reloadlines.md" "$SHIM/stderr" || fail "T9: report_success must name the same Serena path: $(cat "$SHIM/stderr")"

reset_logs
AUDIT_BODY="$SHIM/audit-body.md"
printf '## Completed\n- x (`no/such/file.sh:3`)\n' > "$AUDIT_BODY"
run_script test_label_auditfail "body=$AUDIT_BODY" >/dev/null 2>"$SHIM/stderr" && fail "audit: a body with an unresolvable anchor must abort"
grep -qF 'FAIL: anchor `no/such/file.sh:3`' "$SHIM/stderr" || fail "audit: the failing anchor must be reported: $(cat "$SHIM/stderr")"
grep -qF 'checkpoint audit failed; nothing was written' "$SHIM/stderr" || fail "audit: abort must say nothing was written: $(cat "$SHIM/stderr")"
[ -e "$SHIM/serena.argv" ] || [ -e "$SHIM/bm.argv" ] || [ -e "$SHIM/serena_read.argv" ] || [ -e "$SHIM/bm_read.argv" ] && fail "audit: a failed audit must leave both backends untouched"
reset_logs
out=$(run_script test_label_auditskip "body=$AUDIT_BODY" "audit=skip" 2>"$SHIM/stderr") || fail "audit=skip must bypass the audit: $(cat "$SHIM/stderr")"
echo "$out" | grep -qF -- '- Audit: skipped by audit=skip' || fail "audit=skip must be reported in the reload block: $out"
reset_logs
AUDIT_OK_BODY="$SHIM/audit-ok-body.md"
printf '## Completed\n- x (`%s:1`)\n' "$SCRIPT" > "$AUDIT_OK_BODY"
out=$(run_script test_label_auditpass "body=$AUDIT_OK_BODY" 2>"$SHIM/stderr") || fail "audit: a resolvable body must pass: $(cat "$SHIM/stderr")"
echo "$out" | grep -qF -- '- Audit: passed' || fail "audit: a passing audit must be reported: $out"
reset_logs
AUDIT_PLANS="$SHIM/audit-plans"
mkdir -p "$AUDIT_PLANS"
printf '# Audit plan\n\n- [ ] next\n' > "$AUDIT_PLANS/audit-plan.md"
PLAN_ANCHOR_BODY="$SHIM/plan-anchor-body.md"
printf '## Completed\n- x (`audit-plan.md:3`)\n\n## Next\n- y\n' > "$PLAN_ANCHOR_BODY"
out=$(run_script test_label_auditplan "plan=$AUDIT_PLANS/audit-plan.md" "body=$PLAN_ANCHOR_BODY" 2>"$SHIM/stderr") || fail "audit: plan= must reach the audit so a plan-relative anchor resolves: $(cat "$SHIM/stderr")"
echo "$out" | grep -qF -- '- Audit: passed' || fail "audit: plan-relative anchor must pass: $out"
reset_logs
ROOTS_DIR="$SHIM/other-repo"
mkdir -p "$ROOTS_DIR"
printf 'one\ntwo\n' > "$ROOTS_DIR/elsewhere.sh"
ROOTS_BODY="$SHIM/roots-body.md"
printf '## Completed\n- x (`elsewhere.sh:2`)\n' > "$ROOTS_BODY"
run_script test_label_auditroots "body=$ROOTS_BODY" >/dev/null 2>"$SHIM/stderr" && fail "audit: an anchor in another directory must fail without roots="
reset_logs
out=$(run_script test_label_auditroots "body=$ROOTS_BODY" "roots=$ROOTS_DIR" 2>"$SHIM/stderr") || fail "audit: roots= must reach the audit: $(cat "$SHIM/stderr")"
echo "$out" | grep -qF -- '- Audit: passed' || fail "audit: roots= anchor must pass: $out"

reset_logs
run_script test_label_readback "body=$AUDIT_OK_BODY" >/dev/null 2>"$SHIM/stderr" || fail "readback: first checkpoint failed: $(cat "$SHIM/stderr")"
out=$(run_script test_label_readback "body=$AUDIT_OK_BODY" 2>"$SHIM/stderr") || fail "readback: second checkpoint failed: $(cat "$SHIM/stderr")"
echo "$out" | grep -qF -- '- Verified: serena 2 entries, basic-memory 2 entries' || fail "readback: verified entry counts must be reported: $out"
BACKUPS="$CLAUDE_CONFIG_DIR/checkpoint-backups/test_label_readback"
[ "$(ls "$BACKUPS" | grep -c -- '-serena.md$')" = 1 ] || fail "backup: the second checkpoint must back up the prior Serena document: $(ls "$BACKUPS")"
[ "$(ls "$BACKUPS" | grep -c -- '-basic-memory.md$')" = 1 ] || fail "backup: the second checkpoint must back up the prior Basic-Memory document: $(ls "$BACKUPS")"
[ "$(grep -c '^## [0-9]' "$BACKUPS"/*-serena.md)" = 1 ] || fail "backup: the Serena backup must hold the prior document: $(cat "$BACKUPS"/*-serena.md)"
echo "$out" | grep -qF -- "- Prior documents backed up: $BACKUPS (last 5 per backend kept)" || fail "backup: reload block must name the backup directory: $out"
reset_logs
(SERENA_WRITE_DROPS_HISTORY=once run_script test_label_readback "body=$AUDIT_OK_BODY") >/dev/null 2>"$SHIM/stderr" && fail "readback: a write that lost prior entries must fail"
grep -qF 'Error: Serena readback: 1 entries stored, expected 3 (prior entries lost or duplicated)' "$SHIM/stderr" || fail "readback: Serena loss must be named: $(cat "$SHIM/stderr")"
grep -qF "Error: Serena restored from $BACKUPS/" "$SHIM/stderr" || fail "restore: a Serena loss must be restored from the backup: $(cat "$SHIM/stderr")"
[ "$(grep -c '^## [0-9]' "$SHIM/store_serena_test_label_readback")" = 2 ] || fail "restore: Serena must hold its two prior entries again: $(cat "$SHIM/store_serena_test_label_readback")"
[ "$(grep -c '^## [0-9]' "$SHIM/store_bm_Test_Label_Readback")" = 2 ] || fail "readback: a Serena failure must roll Basic-Memory back to its two prior entries: $(cat "$SHIM/store_bm_Test_Label_Readback")"
reset_logs
(SERENA_WRITE_DROPS_HISTORY=always run_script test_label_readback "body=$AUDIT_OK_BODY") >/dev/null 2>"$SHIM/stderr" && fail "restore: a write that keeps losing entries must fail"
grep -qF "Error: Serena restore failed; its prior document is preserved at $BACKUPS/" "$SHIM/stderr" || fail "restore: an unrestorable loss must name the preserved backup: $(cat "$SHIM/stderr")"
preserved=$(sed -n 's/.*preserved at //p' "$SHIM/stderr")
[ "$(grep -c '^## [0-9]' "$preserved")" = 2 ] || fail "restore: the preserved backup must still hold both prior entries: $preserved"
reset_logs
run_script test_label_readback_bm "body=$AUDIT_OK_BODY" >/dev/null 2>"$SHIM/stderr" || fail "readback: seed for the Basic-Memory case failed: $(cat "$SHIM/stderr")"
mv "$SHIM/dropped_once" "$(scratch_folder)"
(BM_WRITE_DROPS_HISTORY=once run_script test_label_readback_bm "body=$AUDIT_OK_BODY") >/dev/null 2>"$SHIM/stderr" && fail "readback: a Basic-Memory write that lost prior entries must fail"
grep -qF 'Error: Basic-Memory readback: 1 entries stored, expected 2 (prior entries lost or duplicated)' "$SHIM/stderr" || fail "readback: Basic-Memory loss must be named: $(cat "$SHIM/stderr")"
grep -qF "Error: Basic-Memory restored from $CLAUDE_CONFIG_DIR/checkpoint-backups/test_label_readback_bm/" "$SHIM/stderr" || fail "restore: a Basic-Memory loss must be restored from the backup: $(cat "$SHIM/stderr")"
[ "$(grep -c '^## [0-9]' "$SHIM/store_bm_Test_Label_Readback_Bm")" = 1 ] || fail "restore: Basic-Memory must hold its prior entry again: $(cat "$SHIM/store_bm_Test_Label_Readback_Bm")"
reset_logs
i=0
while [ "$i" -lt 6 ]; do
  run_script test_label_prune "body=$AUDIT_OK_BODY" >/dev/null 2>"$SHIM/stderr" || fail "prune: run $i failed: $(cat "$SHIM/stderr")"
  sleep 1
  i=$((i + 1))
done
[ "$(ls "$CLAUDE_CONFIG_DIR/checkpoint-backups/test_label_prune" | grep -c -- '-serena.md$')" = 5 ] || fail "prune: only the last 5 Serena backups are kept: $(ls "$CLAUDE_CONFIG_DIR/checkpoint-backups/test_label_prune")"

reset_logs
run_script test_label_backupfail "body=$AUDIT_OK_BODY" >/dev/null 2>"$SHIM/stderr" || fail "backup-fail: seed failed: $(cat "$SHIM/stderr")"
: > "$CLAUDE_CONFIG_DIR/checkpoint-backups/test_label_backupfail"
reset_logs
run_script test_label_backupfail "body=$AUDIT_OK_BODY" >/dev/null 2>"$SHIM/stderr" && fail "backup-fail: a checkpoint whose backup cannot be written must fail"
grep -qF 'could not back up the serena document before overwriting it' "$SHIM/stderr" || fail "backup-fail: the backup failure must be named: $(cat "$SHIM/stderr")"
grep -qF 'nothing was written to serena' "$SHIM/stderr" || fail "backup-fail: it must say Serena was not written: $(cat "$SHIM/stderr")"
[ -e "$SHIM/serena.argv" ] && fail "backup-fail: Serena must not be overwritten without a backup"
[ -e "$SHIM/bm.argv" ] && fail "backup-fail: Basic-Memory must not be reached"
[ "$(grep -c '^## [0-9]' "$SHIM/store_serena_test_label_backupfail")" = 1 ] || fail "backup-fail: Serena must keep its one prior entry"

reset_logs
run_script test_label_rollback "body=$AUDIT_OK_BODY" >/dev/null 2>"$SHIM/stderr" || fail "rollback: seed failed: $(cat "$SHIM/stderr")"
serena_before=$(cat "$SHIM/store_serena_test_label_rollback")
reset_logs
(BM_WRITE_DROPS_HISTORY=always run_script test_label_rollback "body=$AUDIT_OK_BODY") >/dev/null 2>"$SHIM/stderr" && fail "rollback: a Basic-Memory loss must fail"
grep -qF 'rolling Serena back so both backends hold the same entries' "$SHIM/stderr" || fail "rollback: a Basic-Memory failure must roll Serena back: $(cat "$SHIM/stderr")"
grep -qF "Error: Serena restored from $CLAUDE_CONFIG_DIR/checkpoint-backups/test_label_rollback/" "$SHIM/stderr" || fail "rollback: Serena must report a verified restore: $(cat "$SHIM/stderr")"
[ "$(cat "$SHIM/store_serena_test_label_rollback")" = "$serena_before" ] || fail "rollback: Serena must hold exactly its prior document again: $(cat "$SHIM/store_serena_test_label_rollback")"
grep -qF "Error: Basic-Memory restored from $CLAUDE_CONFIG_DIR/checkpoint-backups/test_label_rollback/" "$SHIM/stderr" || fail "rollback: Basic-Memory must report its own verified restore: $(cat "$SHIM/stderr")"

reset_logs
run_script test_label_leadrollback "body=$AUDIT_OK_BODY" >/dev/null 2>"$SHIM/stderr" || fail "lead-rollback: seed failed: $(cat "$SHIM/stderr")"
(BM_WRITE_DROPS_HISTORY=always BM_READ_LEADING_BLANK=1 SERENA_READ_LEADING_BLANK=1 run_script test_label_leadrollback "body=$AUDIT_OK_BODY") >/dev/null 2>"$SHIM/stderr" && fail "lead-rollback: a Basic-Memory loss must fail"
grep -qF "Error: Basic-Memory restored from $CLAUDE_CONFIG_DIR/checkpoint-backups/test_label_leadrollback/" "$SHIM/stderr" || fail "lead-rollback: a restore read back with leading blank lines must count as held: $(cat "$SHIM/stderr")"
grep -qF "Error: Serena restored from $CLAUDE_CONFIG_DIR/checkpoint-backups/test_label_leadrollback/" "$SHIM/stderr" || fail "lead-rollback: Serena's rollback read back with leading blank lines must count as held: $(cat "$SHIM/stderr")"
grep -qF 'restore failed' "$SHIM/stderr" && fail "lead-rollback: leading blank lines must not turn a good restore into a failed one: $(cat "$SHIM/stderr")"
ls "$CLAUDE_CONFIG_DIR/checkpoint-backups/test_label_leadrollback" | grep -q -- '-restore-failed.md$' && fail "lead-rollback: a good backup must not be renamed as restore-failed"

reset_logs
(BM_WRITE_DROPS_HISTORY=always run_script test_label_rollback_first "body=$AUDIT_OK_BODY") >/dev/null 2>"$SHIM/stderr" || fail "rollback-first: a first checkpoint has nothing to lose, so it must pass: $(cat "$SHIM/stderr")"

reset_logs
run_script test_label_truncate "body=$AUDIT_OK_BODY" >/dev/null 2>"$SHIM/stderr" || fail "truncate: seed failed: $(cat "$SHIM/stderr")"
truncate_before=$(cat "$SHIM/store_serena_test_label_truncate")
(SERENA_WRITE_DROPS_HISTORY=truncate run_script test_label_truncate "body=$AUDIT_OK_BODY") >/dev/null 2>"$SHIM/stderr" && fail "truncate: a Serena write that cut text but kept every heading must fail"
grep -qF 'Error: Serena readback: the stored document differs from what was written' "$SHIM/stderr" || fail "truncate: the content mismatch must be named: $(cat "$SHIM/stderr")"
grep -qF 'Error: Serena restore failed; its prior document is preserved at' "$SHIM/stderr" || fail "truncate: a restore that is cut too must not be reported as held: $(cat "$SHIM/stderr")"
preserved=$(sed -n 's/.*preserved at //p' "$SHIM/stderr")
[ "$(cat "$preserved")" = "$truncate_before" ] || fail "truncate: the preserved backup must equal the prior document"

reset_logs
(BM_FAIL=1 run_script test_label_bmfail_first "body=$AUDIT_OK_BODY") >/dev/null 2>"$SHIM/stderr" && fail "first-bm-fail: must fail"
grep -qF 'Error: Serena held no prior document, so the one this checkpoint created was removed' "$SHIM/stderr" || fail "first-bm-fail: Serena's new memory must be removed: $(cat "$SHIM/stderr")"
grep -qF 'serena memories delete test_label_bmfail_first' "$SHIM/serena_delete.argv" || fail "first-bm-fail: the delete must target the label: $(cat "$SHIM/serena_delete.argv")"
grep -qF 'returned no permalink for this write, so nothing was deleted' "$SHIM/stderr" || fail "first-bm-fail: without a permalink Basic-Memory must not be deleted by title: $(cat "$SHIM/stderr")"
[ -e "$SHIM/bm_delete.argv" ] && fail "first-bm-fail: no delete may run without a permalink: $(cat "$SHIM/bm_delete.argv")"

reset_logs
(BM_WRITE_DROPS_HISTORY=empty run_script test_label_bmverify_first "body=$AUDIT_OK_BODY") >/dev/null 2>"$SHIM/stderr" && fail "first-bm-verify: a first Basic-Memory write that fails its readback must fail"
grep -qE "basic-memory tool delete --identifier projects/[^ ]+/Test_Label_Bmverify_First( |$)" "$SHIM/bm_delete.argv" || fail "first-bm-verify: the delete must use the permalink, never the bare title: $(cat "$SHIM/bm_delete.argv" 2>&1)"
grep -qF 'Error: Basic-Memory held no prior document, so the one this checkpoint created was removed' "$SHIM/stderr" || fail "first-bm-verify: the removal must be verified and reported: $(cat "$SHIM/stderr")"
[ ! -e "$SHIM/store_bm_Test_Label_Bmverify_First" ] || fail "first-bm-verify: the note this checkpoint created must be gone"
[ ! -e "$SHIM/store_serena_test_label_bmverify_first" ] || fail "first-bm-verify: Serena's first memory must be removed too"

reset_logs
run_script test_label_bmtruncate "body=$AUDIT_OK_BODY" >/dev/null 2>"$SHIM/stderr" || fail "bm-truncate: seed failed: $(cat "$SHIM/stderr")"
bm_truncate_before=$(cat "$SHIM/store_bm_Test_Label_Bmtruncate")
serena_truncate_before=$(cat "$SHIM/store_serena_test_label_bmtruncate")
(BM_WRITE_DROPS_HISTORY=truncate run_script test_label_bmtruncate "body=$AUDIT_OK_BODY") >/dev/null 2>"$SHIM/stderr" && fail "bm-truncate: a Basic-Memory write that cut text but kept every heading must fail"
grep -qF 'Error: Basic-Memory readback: the stored document differs from what was written' "$SHIM/stderr" || fail "bm-truncate: the content mismatch must be named: $(cat "$SHIM/stderr")"
grep -qF 'Error: Basic-Memory restore failed; its prior document is preserved at' "$SHIM/stderr" || fail "bm-truncate: a restore that is cut too must not be reported as held: $(cat "$SHIM/stderr")"
bm_preserved=$(sed -n 's/.*Basic-Memory restore failed; its prior document is preserved at //p' "$SHIM/stderr")
[ "$(cat "$bm_preserved")" = "$bm_truncate_before" ] || fail "bm-truncate: the preserved backup must equal the prior note"
[ "$(cat "$SHIM/store_serena_test_label_bmtruncate")" = "$serena_truncate_before" ] || fail "bm-truncate: Serena must be rolled back to its prior document"

grep -qF -- '-basic-memory-restore-failed.md' "$SHIM/stderr" || fail "bm-truncate: a backup a failed restore points to must be renamed out of pruning: $(cat "$SHIM/stderr")"
[ -f "$bm_preserved" ] || fail "bm-truncate: the renamed backup must exist: $bm_preserved"

reset_logs
run_script test_label_leadread "body=$AUDIT_OK_BODY" >/dev/null 2>"$SHIM/stderr" || fail "leading-read: seed failed: $(cat "$SHIM/stderr")"
out=$(BM_READ_LEADING_BLANK=1 SERENA_READ_LEADING_BLANK=1 run_script test_label_leadread "body=$AUDIT_OK_BODY" 2>"$SHIM/stderr") || fail "leading-read: a document read back with leading blank lines (Basic-Memory's frontmatter separator) must still verify: $(cat "$SHIM/stderr")"
echo "$out" | grep -qF -- '- Verified: serena 2 entries, basic-memory 2 entries' || fail "leading-read: both backends must verify: $out"
grep -qF 'differs from what was written' "$SHIM/stderr" && fail "leading-read: leading blank lines are not a content difference: $(cat "$SHIM/stderr")"

# Retry with at=: a backend whose newest entry has the heading is skipped (R1-R9).
RT="2026-12-17T10:00:00+09:00"
seed_serena() { printf '# %s\n\n## %s\n\nold\n' "$1" "$RT" > "$SHIM/store_serena_$1"; }
seed_bm() { printf '# %s\n\n## %s\n\nold\n' "$1" "$RT" > "$SHIM/store_bm_$2"; }
heading_count() { grep -c -- "^## $RT\$" "$1"; }

reset_logs
seed_serena test_label_r1; seed_bm test_label_r1 Test_Label_R1
run_script test_label_r1 "body=$AUDIT_OK_BODY" "at=$RT" >/dev/null 2>"$SHIM/stderr" || fail "R1: both hold the heading: $(cat "$SHIM/stderr")"
[ -e "$SHIM/serena.argv" ] && fail "R1: Serena must not be written"
[ -e "$SHIM/bm.argv" ] && fail "R1: Basic-Memory must not be written"
[ "$(heading_count "$SHIM/store_serena_test_label_r1")" = 1 ] || fail "R1: Serena must hold the heading once"

reset_logs
seed_serena test_label_r2
run_script test_label_r2 "body=$AUDIT_OK_BODY" "at=$RT" >/dev/null 2>"$SHIM/stderr" || fail "R2: $(cat "$SHIM/stderr")"
[ -e "$SHIM/serena.argv" ] && fail "R2: Serena must not be written"
[ -e "$SHIM/bm.argv" ] || fail "R2: Basic-Memory must be written"
[ "$(heading_count "$SHIM/store_serena_test_label_r2")" = 1 ] || fail "R2: Serena must hold the heading once"
[ "$(heading_count "$SHIM/store_bm_Test_Label_R2")" = 1 ] || fail "R2: Basic-Memory must hold the heading once"

reset_logs
seed_bm test_label_r3 Test_Label_R3
run_script test_label_r3 "body=$AUDIT_OK_BODY" "at=$RT" >/dev/null 2>"$SHIM/stderr" || fail "R3: $(cat "$SHIM/stderr")"
[ -e "$SHIM/serena.argv" ] || fail "R3: Serena must be written"
[ -e "$SHIM/bm.argv" ] && fail "R3: Basic-Memory must not be written"
[ "$(heading_count "$SHIM/store_serena_test_label_r3")" = 1 ] || fail "R3: Serena must hold the heading once"
[ "$(heading_count "$SHIM/store_bm_Test_Label_R3")" = 1 ] || fail "R3: Basic-Memory must hold the heading once"

reset_logs
printf '# test_label_r4\n\n## 2026-12-01T10:00:00+09:00\n\nold\n' > "$SHIM/store_serena_test_label_r4"
printf '# test_label_r4\n\n## 2026-12-01T10:00:00+09:00\n\nold\n' > "$SHIM/store_bm_Test_Label_R4"
run_script test_label_r4 "body=$AUDIT_OK_BODY" "at=$RT" >/dev/null 2>"$SHIM/stderr" || fail "R4: $(cat "$SHIM/stderr")"
[ "$(heading_count "$SHIM/store_serena_test_label_r4")" = 1 ] && [ "$(heading_count "$SHIM/store_bm_Test_Label_R4")" = 1 ] || fail "R4: both must be written once"
[ "$(grep -c '^## [0-9]' "$SHIM/store_serena_test_label_r4")" = 2 ] || fail "R4: Serena must keep its prior entry"

reset_logs
run_script test_label_r5 "body=$AUDIT_OK_BODY" "at=$RT" >/dev/null 2>"$SHIM/stderr" || fail "R5: first checkpoint with at=: $(cat "$SHIM/stderr")"
[ "$(heading_count "$SHIM/store_serena_test_label_r5")" = 1 ] && [ "$(heading_count "$SHIM/store_bm_Test_Label_R5")" = 1 ] || fail "R5: both must hold the heading once"

reset_logs
seed_serena test_label_r6
serena_r6=$(cat "$SHIM/store_serena_test_label_r6")
(BM_FAIL=1 run_script test_label_r6 "body=$AUDIT_OK_BODY" "at=$RT") >/dev/null 2>"$SHIM/stderr" && fail "R6: a Basic-Memory failure must fail"
[ "$(cat "$SHIM/store_serena_test_label_r6")" = "$serena_r6" ] || fail "R6: the skipped Serena document must stay as it is"
grep -qF "Serena was not written by this run" "$SHIM/stderr" || fail "R6: the skipped Serena must be named: $(cat "$SHIM/stderr")"

for bad in "2026-12-17T10:00:00+0900" "2026-12-17T10:00:00+9:00" "2026-12-17 10:00:00+09:00" "2026-12-17T10:00:00Z"; do
  reset_logs
  run_script test_label_r7 "body=$AUDIT_OK_BODY" "at=$bad" >/dev/null 2>"$SHIM/stderr" && fail "R7: at=$bad must fail"
  grep -qF 'Error: at=' "$SHIM/stderr" || fail "R7: at=$bad must be named: $(cat "$SHIM/stderr")"
  [ -e "$SHIM/serena_read.argv" ] || [ -e "$SHIM/bm_read.argv" ] || [ -e "$SHIM/serena.argv" ] && fail "R7: no backend may be called for at=$bad"
done

for bad in "$(printf '%s\n.' "$RT")" "--help"; do
  reset_logs
  run_script test_label_r7 "body=$AUDIT_OK_BODY" "at=${bad%.}" >/dev/null 2>"$SHIM/stderr" && fail "R7: at=${bad} must fail"
  grep -qF 'Error: at=' "$SHIM/stderr" || fail "R7: at=${bad} must be named: $(cat "$SHIM/stderr")"
  [ -e "$SHIM/serena_read.argv" ] || [ -e "$SHIM/bm_read.argv" ] || [ -e "$SHIM/serena.argv" ] && fail "R7: no backend may be called for at=${bad}"
done

reset_logs
printf '# test_label_r10\n\n## 2026-12-01T10:00:00+09:00\n\nold\n' > "$SHIM/store_serena_test_label_r10"
serena_r10=$(cat "$SHIM/store_serena_test_label_r10")
(BM_FAIL=1 run_script test_label_r10 "body=$AUDIT_OK_BODY" "at=$RT") >/dev/null 2>"$SHIM/stderr" && fail "R10: a Basic-Memory failure must fail"
grep -qF 'rolling Serena back' "$SHIM/stderr" || fail "R10: a Serena this run wrote must be rolled back: $(cat "$SHIM/stderr")"
[ "$(cat "$SHIM/store_serena_test_label_r10")" = "$serena_r10" ] || fail "R10: Serena must hold its prior document again"

reset_logs
run_script test_label_r8 "body=$AUDIT_OK_BODY" >/dev/null 2>"$SHIM/stderr" || fail "R8: $(cat "$SHIM/stderr")"
r8_ts=$(sed -n 's/^## //p' "$SHIM/store_serena_test_label_r8" | head -1)
grep -qF "Checkpoint entry heading: ${r8_ts} (retry with at=${r8_ts})" "$SHIM/stderr" || fail "R8: the start line must name the heading: $(cat "$SHIM/stderr")"

reset_logs
run_script test_label_r9 "body=$AUDIT_OK_BODY" >/dev/null 2>&1 || fail "R9: seed 1"
run_script test_label_r9 "body=$AUDIT_OK_BODY" >/dev/null 2>&1 || fail "R9: seed 2"
(SERENA_WRITE_DROPS_HISTORY=always run_script test_label_r9 "body=$AUDIT_OK_BODY" "at=$RT") >/dev/null 2>"$SHIM/stderr" && fail "R9: an unrestorable write must fail"
grep -qF "rerun with at=$RT" "$SHIM/stderr" || fail "R9: a failed restore must name the value to rerun with: $(cat "$SHIM/stderr")"

reset_logs
run_script test_label_cross "body=$AUDIT_OK_BODY" >/dev/null 2>"$SHIM/stderr" || fail "cross: seed failed: $(cat "$SHIM/stderr")"
bm_before=$(cat "$SHIM/store_bm_Test_Label_Cross")
(SERENA_FAIL=1 run_script test_label_cross "body=$AUDIT_OK_BODY") >/dev/null 2>"$SHIM/stderr" && fail "cross: a Serena failure must fail"
grep -qF "Error: Basic-Memory restored from $CLAUDE_CONFIG_DIR/checkpoint-backups/test_label_cross/" "$SHIM/stderr" || fail "cross: Basic-Memory must report its rollback: $(cat "$SHIM/stderr")"
[ "$(cat "$SHIM/store_bm_Test_Label_Cross")" = "$bm_before" ] || fail "cross: Basic-Memory must hold its prior document again"

reset_logs
(SERENA_FAIL=1 BM_FAIL=1 run_script test_label_cross "body=$AUDIT_OK_BODY") >/dev/null 2>"$SHIM/stderr" && fail "both: must fail"
grep -qF 'Error: Serena write failed' "$SHIM/stderr" || fail "both: the Serena failure must be reported: $(cat "$SHIM/stderr")"
grep -qF 'Error: Basic-Memory write failed' "$SHIM/stderr" || fail "both: the Basic-Memory failure must be reported: $(cat "$SHIM/stderr")"
grep -qF 'rolling' "$SHIM/stderr" && fail "both: there is nothing to roll back: $(cat "$SHIM/stderr")"

reset_logs
(SERENA_FAIL=1 BM_ONE_WRITE="$SHIM/bm-one-write" run_script test_label_cross "body=$AUDIT_OK_BODY" "at=$RT") >/dev/null 2>"$SHIM/stderr" && fail "cross-restore: must fail"
grep -qF 'Error: Basic-Memory restore failed; its prior document is preserved at' "$SHIM/stderr" || fail "cross-restore: a rollback that fails must be reported: $(cat "$SHIM/stderr")"
grep -qF "rerun with at=$RT" "$SHIM/stderr" || fail "cross-restore: the rerun value must be named: $(cat "$SHIM/stderr")"

reset_logs
printf '# test_label_crossskip\n\n## %s\n\nold\n' "$RT" > "$SHIM/store_bm_Test_Label_Crossskip"
(SERENA_FAIL=1 run_script test_label_crossskip "body=$AUDIT_OK_BODY" "at=$RT") >/dev/null 2>"$SHIM/stderr" && fail "cross-skip: must fail"
[ -e "$SHIM/bm.argv" ] && fail "cross-skip: a skipped Basic-Memory is never rolled back: $(cat "$SHIM/bm.argv")"
grep -qF 'Basic-Memory was not written by this run' "$SHIM/stderr" || fail "cross-skip: the skip must be reported: $(cat "$SHIM/stderr")"

for spoiled in empty unreadable; do
  reset_logs
  run_script "test_label_spoil_$spoiled" "body=$AUDIT_OK_BODY" >/dev/null 2>"$SHIM/stderr" || fail "spoiled backup: seed failed: $(cat "$SHIM/stderr")"
  serena_before=$(cat "$SHIM/store_serena_test_label_spoil_$spoiled")
  RENDEZVOUS="$(scratch_folder)"
  (export RENDEZVOUS; BM_SPOILS_BACKUP="$spoiled" BM_SPOILS_LABEL="test_label_spoil_$spoiled" run_script "test_label_spoil_$spoiled" "body=$AUDIT_OK_BODY") >/dev/null 2>"$SHIM/stderr" && fail "spoiled backup ($spoiled): must fail"
  [ "$(cat "$SHIM/store_serena_test_label_spoil_$spoiled")" = "$serena_before" ] || fail "spoiled backup ($spoiled): Serena must hold its prior document again: $(cat "$SHIM/stderr")"
done

reset_logs
run_script test_label_died "body=$AUDIT_OK_BODY" >/dev/null 2>"$SHIM/stderr" || fail "died: seed failed: $(cat "$SHIM/stderr")"
bm_before=$(cat "$SHIM/store_bm_Test_Label_Died")
(SERENA_KILLS_WRITER=1 run_script test_label_died "body=$AUDIT_OK_BODY") >/dev/null 2>"$SHIM/stderr" && fail "died: a Serena write that dies must fail"
grep -qF "check Serena for this entry; its prior document, if it had one, is backed up under $CLAUDE_CONFIG_DIR/checkpoint-backups/test_label_died" "$SHIM/stderr" || fail "died: the message must name the backup folder: $(cat "$SHIM/stderr")"
grep -qF "Serena may hold this checkpoint's entry; rerun with at=" "$SHIM/stderr" || fail "died: the rerun value must be named: $(cat "$SHIM/stderr")"
[ "$(cat "$SHIM/store_bm_Test_Label_Died")" = "$bm_before" ] || fail "died: Basic-Memory must be rolled back"

reset_logs
{ printf '# test_label_partial\n\n## 2026-12-01T10:00:00+09:00\n\n'; head -c 30000 /dev/zero | tr '\0' '\001'; } > "$SHIM/store_serena_test_label_partial"
(trap '' XFSZ; ulimit -f 80; run_script test_label_partial "body=$AUDIT_OK_BODY") >/dev/null 2>"$SHIM/stderr" && fail "partial state: a state file cut short must fail"
grep -qF "check Serena for this entry" "$SHIM/stderr" || fail "partial state: it must be reported: $(cat "$SHIM/stderr")"
[ ! -e "$SHIM/store_bm_Test_Label_Partial" ] || fail "partial state: Basic-Memory must be rolled back"

LEAKED_FLAGS=$(leaked_real_flags)
[ -z "$LEAKED_FLAGS" ] || fail "T10: test run leaked reload flags recorded under $SHIM into $HOME/.claude/plans: $LEAKED_FLAGS"
[ "$(ls "$CLAUDE_CONFIG_DIR/plans"/.pending-memory-restore-* 2>/dev/null | wc -l | tr -d ' ')" -gt 0 ] || fail "T10: the suite must have written its flags under the isolated CLAUDE_CONFIG_DIR"
grep -qF -- "$SUITE_MARKER" "$CLAUDE_CONFIG_DIR/plans"/.pending-memory-restore-* || fail "T10: the suite's flags must record a working directory under $SHIM, or the leak check above matches nothing"

grep -nE -e '(^|[^a-zA-Z_])(rm|rmdir|unlink)([^a-zA-Z_]|$)|-delete([^a-zA-Z_-]|$)' "$SCRIPT" && fail "write-checkpoint.sh must not erase anything: move the file aside instead"

# The record of the checkpoint in the session state, in its own subshell.
(
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
SCRIPT="$HERE/../../../smith-checkpoint/scripts/write-checkpoint.sh"
STATE_SCRIPT="$HERE/../../../smith-ctx-claude/scripts/ctx-reset-state.sh"

fail() { echo "FAIL: $1"; exit 1; }
pass() { echo "PASS: write-checkpoint-state - $1"; }

install_fake_stores() {
  cat > "$1/uvx" <<'EOF'
#!/bin/bash
value_after() {
  local token="$1" found=0 arg
  shift
  for arg in "$@"; do
    [ "$found" = 1 ] && { printf '%s' "$arg"; return 0; }
    [ "$arg" = "$token" ] && found=1
  done
}
store_of() { printf '%s/store_%s_%s' "$FAKE_STORE_DIR" "$1" "$(printf '%s' "$2" | tr -c 'A-Za-z0-9_.-' '_')"; }
argv="$(basename "$0") $*"
case "$argv" in
  *"serena memories read"*)
    label=$(value_after read "$@")
    store=$(store_of serena "$label")
    [ -f "$store" ] || { echo "Memory named '$label' not found" >&2; exit 1; }
    cat "$store"
    ;;
  *"serena memories write"*)
    value_after --content "$@" > "$(store_of serena "$(value_after write "$@")")"
    ;;
  *"basic-memory tool read --help"*) ;;
  *"basic-memory tool read "*)
    title=$(value_after read "$@")
    title="${title##*/}"
    store=$(store_of bm "$title")
    [ -f "$store" ] || { printf 'Error: {"error": "NOT_FOUND", "message": "No note matches %s"}\n' "$title" >&2; exit 1; }
    jq -Rs --arg title "$title" --arg file_path "$(cat "$store.folder")/$title.md" '{title: $title, file_path: $file_path, content: .}' < "$store"
    ;;
  *"basic-memory tool write "*)
    title=$(value_after --title "$@")
    folder=$(value_after --directory "$@")
    store=$(store_of bm "$title")
    value_after --content "$@" > "$store"
    printf '%s' "$folder" > "$store.folder"
    printf '{"action": "updated", "permalink": "%s/%s"}\n' "$folder" "$title"
    ;;
esac
exit 0
EOF
  chmod +x "$1/uvx"
  ln -s uvx "$1/basic-memory"
}

new_sandbox() {
  TMP=$(scratch_folder)
  mkdir -p "$TMP/claude-home/plans" "$TMP/bin" "$TMP/stores" "$TMP/work"
  install_fake_stores "$TMP/bin"
  export PATH="$TMP/bin:$ORIGINAL_PATH"
  export FAKE_STORE_DIR="$TMP/stores"
  export CLAUDE_CONFIG_DIR="$TMP/claude-home"
  export _SMITH_PPID=12345
  unset BASIC_MEMORY_CONFIG_DIR BASIC_MEMORY_HOME BASIC_MEMORY_MCP_PROJECT CLAUDE_CODE_SESSION_ID
}

checkpoint() {
  (cd "$TMP/work" && bash "$1" "$2" 2>"$TMP/stderr")
}

ORIGINAL_PATH="$PATH"

new_sandbox
OUT=$(CLAUDE_CODE_SESSION_ID=s1 checkpoint "$SCRIPT" test_label_state) || fail "the checkpoint should succeed: $(cat "$TMP/stderr")"
RESTORE_FLAG=$(find "$CLAUDE_CONFIG_DIR/plans" -name '.pending-memory-restore-*')
[ -n "$RESTORE_FLAG" ] || fail "the checkpoint should write a restore flag: $OUT"
[ "$("$STATE_SCRIPT" s1 show)" = "state=checkpointed" ] || fail "a checkpoint written with no recorded start should record the session as checkpointed, got $("$STATE_SCRIPT" s1 show)"
[ "$("$STATE_SCRIPT" s1 show-field label)" = test_label_state ] || fail "the record should carry the checkpoint label, got $("$STATE_SCRIPT" s1 show-field label)"
[ "$("$STATE_SCRIPT" s1 show-field flag)" = "$RESTORE_FLAG" ] || fail "the record should carry the restore flag path $RESTORE_FLAG, got $("$STATE_SCRIPT" s1 show-field flag)"
pass "a checkpoint written with no recorded start records the session as checkpointed with its label and restore flag"

new_sandbox
checkpoint "$SCRIPT" test_label_nosession > /dev/null || fail "a checkpoint without a session id should succeed: $(cat "$TMP/stderr")"
[ -z "$(find "$CLAUDE_CONFIG_DIR/plans" -name '.ctx-reset-state-*')" ] || fail "a checkpoint without a session id should record no state"
pass "a checkpoint without a session id succeeds and records no state"

new_sandbox
LONE_TREE="$TMP/lone-tree"
mkdir -p "$LONE_TREE/smith-checkpoint/scripts"
cp "$SCRIPT" "$HERE/../../../smith-checkpoint/scripts/audit-checkpoint.sh" "$LONE_TREE/smith-checkpoint/scripts/"
CLAUDE_CODE_SESSION_ID=s1 checkpoint "$LONE_TREE/smith-checkpoint/scripts/write-checkpoint.sh" test_label_nostatescript > /dev/null || fail "a missing state script should not fail the checkpoint: $(cat "$TMP/stderr")"
grep -q 'not recorded in the session state' "$TMP/stderr" || fail "a missing state script should be reported on stderr: $(cat "$TMP/stderr")"
pass "a missing state script is reported and does not fail the checkpoint"

new_sandbox
TREE="$TMP/tree"
mkdir -p "$TREE/smith-checkpoint/scripts" "$TREE/smith-ctx-claude/scripts"
cp "$SCRIPT" "$HERE/../../../smith-checkpoint/scripts/audit-checkpoint.sh" "$TREE/smith-checkpoint/scripts/"
printf '#!/bin/bash\necho "state script broken" >&2\nexit 1\n' > "$TREE/smith-ctx-claude/scripts/ctx-reset-state.sh"
chmod +x "$TREE/smith-ctx-claude/scripts/ctx-reset-state.sh"
CLAUDE_CODE_SESSION_ID=s1 checkpoint "$TREE/smith-checkpoint/scripts/write-checkpoint.sh" test_label_brokenstate > /dev/null || fail "a failing state script should not fail the checkpoint: $(cat "$TMP/stderr")"
grep -q 'state script broken' "$TMP/stderr" || fail "a failing state script should be reported on stderr: $(cat "$TMP/stderr")"
[ -s "$FAKE_STORE_DIR/store_serena_test_label_brokenstate" ] || fail "a failing state script should leave the Serena entry written"
pass "a failing state script is reported and does not fail the checkpoint"

new_sandbox
"$STATE_SCRIPT" s1 checkpoint-started > /dev/null
CLAUDE_CODE_SESSION_ID=s1 checkpoint "$SCRIPT" test_label_started > /dev/null || fail "the checkpoint after its start was recorded should succeed: $(cat "$TMP/stderr")"
RESTORE_FLAG=$(find "$CLAUDE_CONFIG_DIR/plans" -name '.pending-memory-restore-*')
[ "$("$STATE_SCRIPT" s1 show)" = "state=checkpointed" ] || fail "a checkpoint written during its recorded procedure should record checkpointed, got $("$STATE_SCRIPT" s1 show)"
[ "$("$STATE_SCRIPT" s1 show-field label)" = test_label_started ] || fail "the record should carry the label, got $("$STATE_SCRIPT" s1 show-field label)"
[ "$("$STATE_SCRIPT" s1 show-field flag)" = "$RESTORE_FLAG" ] || fail "the record should carry the restore flag $RESTORE_FLAG, got $("$STATE_SCRIPT" s1 show-field flag)"
[ -n "$("$STATE_SCRIPT" s1 show-field written_at)" ] || fail "the record should carry the write time"
pass "a checkpoint written after its start was recorded records the label, the restore flag and the write time"

new_sandbox
"$STATE_SCRIPT" s1 checkpoint-written label=test_label_handed_on flag= > /dev/null
"$STATE_SCRIPT" s1 stop high=1 active=0 dispatch=on worked=0 > /dev/null
CLAUDE_CODE_SESSION_ID=s1 checkpoint "$SCRIPT" test_label_unrecorded > /dev/null || fail "a checkpoint the state does not record should still succeed: $(cat "$TMP/stderr")"
grep -q 'unspecified - continued' "$TMP/stderr" || fail "a state answer other than the recorded checkpoint should be reported on stderr: $(cat "$TMP/stderr")"
pass "a state answer that does not record the checkpoint is reported and does not fail the checkpoint"

new_sandbox
CLAUDE_CODE_SESSION_ID=s1 checkpoint "$SCRIPT" test_label_first > /dev/null || fail "the first checkpoint should succeed: $(cat "$TMP/stderr")"
CLAUDE_CODE_SESSION_ID=s1 checkpoint "$SCRIPT" test_label_second > /dev/null || fail "the second checkpoint should succeed: $(cat "$TMP/stderr")"
grep -q 'did not record the checkpoint' "$TMP/stderr" && fail "the second checkpoint should be recorded: $(cat "$TMP/stderr")"
[ "$("$STATE_SCRIPT" s1 show-field label)" = test_label_second ] || fail "the record should carry the second label, got $("$STATE_SCRIPT" s1 show-field label)"
RECORDED_FLAG=$("$STATE_SCRIPT" s1 show-field flag)
[ -f "$RECORDED_FLAG" ] || fail "the recorded restore flag should exist: $RECORDED_FLAG"
[ "$(sed -n '4p' "$RECORDED_FLAG")" = test_label_second ] || fail "the recorded restore flag should name the second label: $RECORDED_FLAG"
pass "a second checkpoint written in the same session replaces the recorded label and restore flag"
) || exit 1

echo "PASS: write-checkpoint"
