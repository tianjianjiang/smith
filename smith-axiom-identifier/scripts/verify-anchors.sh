#!/bin/sh
LC_ALL=C
export LC_ALL
LINE_BREAK_MARK="$(printf '\001')"
POINTER_NOTICE='Pointers in this file need the smith-axiom skills; if one is not loaded, stop and ask the user.'

usage_text() {
  echo "usage: sh verify-anchors.sh [--signatures [--committed]] [ROOT]"
  echo "       sh verify-anchors.sh --hash FILE HEADING_LINE"
  echo "       sh verify-anchors.sh --help"
  echo "  ROOT          a git checkout; default: the checkout around the current folder"
  echo "  --signatures  also verify the signature of the commit that last changed each anchored smith-axiom-* skill"
  echo "  --committed   with --signatures, also fail such a skill with uncommitted changes"
  echo "  --hash        print the SHA-256 of the section whose heading is on HEADING_LINE of FILE"
  echo "  --help        print this text and every message the check can print"
}

usage() {
  usage_text >&2
  exit 2
}

help() {
  usage_text
  cat <<'EOF'

Exit status 0: no problem. Each problem below prints one line and gives exit status 1:
  «file»: cannot be read
  «file»:«line»: malformed anchor, expected <a name="«label»-v«MAJOR».«MINOR».«PATCH»-sha256-«64 lowercase hex»"></a>: «anchor»
  «file»:«line»: anchor «id» is not directly above a heading
  «file»:«line»: a code fence opened here is never closed, so the rest of the file is not checked
  «file»:«line»: a heading-like line inside an HTML comment or HTML block, where a reader sees no heading but the check would end a section; move it out of the HTML or indent it
  «file»:«line»: an anchor-shaped line inside an HTML comment or HTML block, which the section hash leaves out although a reader of the raw file sees it; move it out of the HTML
  «file»:«line»: duplicate anchor «id»
  «file»:«line»: anchor «id» is outside a smith-axiom-* skill's SKILL.md and the docs/ folder
  «file»:«line»: anchor «id» does not match its section, whose SHA-256 is «hash»
  «file»: a smith-axiom-* skill that holds no anchor
  «file»:«line»: holds anchors but is not on the "Always loaded" line of AGENTS.md
  «file»:«line»: a file with pointers needs the pointer notice line once, above its first pointer: «notice»
  «file»:«line»: malformed pointer, expected @«skill»/SKILL.md#«label»-v«MAJOR».«MINOR».«PATCH»-sha256-«64 lowercase hex»: «pointer»
  «file»:«line»: pointer target «file» is not a smith-axiom-* skill
  «file»:«line»: pointer target «file» lacks the anchor «id»
  «file»:«line»: malformed document reference, expected «path»#«label»-v«MAJOR».«MINOR».«PATCH»-sha256-«64 lowercase hex»: «reference»
  «file»:«line»: document reference «path» lacks the anchor «id»
  «file»:«line»: a skill file holds the document reference «reference»; a skill cites only anchors of smith-axiom-* skills
  «folder»: no tracked Markdown files to check
  «file»: a tracked Markdown file whose name holds a line break (shown as ?) cannot be checked; rename it
With --signatures, also:
  «file»: holds anchors but was never committed, so its signature cannot be verified until it is committed
  «file»: last changed by unpushed commit «commit», whose signature git reports as «letter»; only G counts
  «file»: last changed by pushed commit «commit», which GitHub does not verify
  «file»: last changed by pushed commit «commit», signed by no GitHub account
  «file»: last changed by pushed commit «commit», signed by «account», whose role on «repository» is «role»; only maintain or admin count
  «file»: last changed by pushed commit «commit», signed by web-flow, which no merged pull request in «repository» holds
  «file»: last changed by pushed commit «commit», signed by web-flow for pull request «number», which names no merged_by account
  «file»: last changed by commit «commit», which is on a remote but not in the trusted repository «repository»
With --signatures --committed, also:
  «file»: has uncommitted changes, unverifiable until committed

Exit status 2: the check cannot run or verify, and prints one of these:
  a usage text, for bad arguments
  verify-anchors: neither sha256sum nor shasum is installed; install one to compute SHA-256
  verify-anchors: the SHA-256 tool («tool») failed: «detail»
  verify-anchors: the SHA-256 tool («tool») printed '«output»', not 64 lowercase hex characters
  verify-anchors: could not hash the section of «file» whose heading is on line «line»
  verify-anchors: could not scan the pointers of «file»
  verify-anchors: «folder» is not inside a git checkout
  verify-anchors: could not list the tracked files of «folder»: «detail»
  verify-anchors: no such file: «file»
  verify-anchors: line «line» of «file» is not a Markdown heading
With --signatures, also:
  verify-anchors: git could not tell whether «folder» is a shallow clone: «detail»
  verify-anchors: «folder» is a shallow clone, so the commit that last changed «file» may be missing; fetch the full history (git fetch --unshallow) to verify signatures
  verify-anchors: git answered '«answer»' when asked whether «folder» is a shallow clone; expected true or false
  verify-anchors: git could not read the history of «file»
  verify-anchors: git could not tell whether a remote holds commit «commit»: «detail»
  verify-anchors: cannot verify commit «commit»: «program» is not installed
  verify-anchors: cannot verify commit «commit»: gh is not installed
  verify-anchors: cannot verify commit «commit»: no trusted repository; set GITHUB_REPOSITORY or name one with gh repo set-default («detail»)
  verify-anchors: cannot verify commit «commit»: the trusted repository '«repository»' is not OWNER/REPO
  verify-anchors: cannot verify commit «commit» on GitHub: «detail»
  verify-anchors: cannot verify commit «commit»: GitHub answered '«answer»'
  verify-anchors: cannot verify commit «commit»: GitHub named the account '«account»'
  verify-anchors: cannot verify commit «commit»: the role of «account» on «repository» cannot be read: «detail»
  verify-anchors: cannot verify commit «commit»: the role of «account» on «repository» cannot be read: GitHub gave no role_name
  verify-anchors: cannot verify commit «commit»: its pull requests in «repository» cannot be listed: «detail»
  verify-anchors: cannot verify commit «commit»: pull request «number» in «repository» cannot be read: «detail»

Not checked: version bumps, re-read claims, setext or indented headings, backticks around pointers, heading links into lower skills. Pointers in code fences are checked.
EOF
  exit 0
}

pick_sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    SHA256="sha256sum"
  elif command -v shasum >/dev/null 2>&1; then
    SHA256="shasum -a 256"
  else
    echo "verify-anchors: neither sha256sum nor shasum is installed; install one to compute SHA-256" >&2
    exit 2
  fi
}

FENCE_AWK='
function fence_run(s,    t) {
  if (s ~ /^    /) return 0
  t = s
  sub(/^ +/, "", t)
  if (t ~ /^```/) { match(t, /^`+/); run_char = "`" }
  else if (t ~ /^~~~/) { match(t, /^~+/); run_char = "~" }
  else return 0
  run_length = RLENGTH
  run_rest = substr(t, RLENGTH + 1)
  return 1
}
function track_fence(s) {
  if (!fence_run(s)) return 0
  if (open_char == "") {
    if (run_char == "`" && index(run_rest, "`") > 0) return 0
    open_char = run_char
    open_length = run_length
    open_line = FNR
    return 1
  }
  if (run_char == open_char && run_length >= open_length && run_rest ~ /^[ \t]*$/) {
    open_char = ""
    return 1
  }
  return 0
}
function heading_level(s) {
  if (s !~ /^#+([ \t]|$)/) return 0
  match(s, /^#+/)
  return RLENGTH <= 6 ? RLENGTH : 0
}
function is_anchor_line(s) { return s ~ /^<a name="[^"]*"><\/a>$/ }
function normalized(s) {
  sub(/\r$/, "", s)
  sub(/[ \t]+$/, "", s)
  return s
}
'

canonical_section() {
  awk -v start="$2" "$FENCE_AWK"'
    { line = normalized($0) }
    NR < start { next }
    NR == start {
      depth = heading_level(line)
      if (depth == 0) { failed = 1; exit }
      print $0
      next
    }
    {
      if (open_char == "") {
        level = heading_level(line)
        if (level > 0 && level <= depth) exit
        if (is_anchor_line(line)) next
      }
      track_fence(line)
      print $0
    }
    END { if (failed || NR < start) exit 3 }
  ' "$1"
}

section_hash() {
  canonical_section "$1" "$2" > "$WORK/section" || return 1
  $SHA256 < "$WORK/section" > "$WORK/digest" 2> "$WORK/digest-errors" ||
    stop "the SHA-256 tool ($SHA256) failed: $(cat "$WORK/digest-errors")"
  digest="$(awk '{ print $1; exit }' "$WORK/digest")"
  case "$digest" in
    *[!0-9a-f]* | '') stop "the SHA-256 tool ($SHA256) printed '$(cat "$WORK/digest")', not 64 lowercase hex characters" ;;
  esac
  [ "${#digest}" = 64 ] || stop "the SHA-256 tool ($SHA256) printed '$(cat "$WORK/digest")', not 64 lowercase hex characters"
  printf '%s\n' "$digest"
}

VALID_ID_AWK='
function valid_id(id,    at, versioned, digest) {
  at = index(id, "-sha256-")
  if (at == 0) return 0
  versioned = substr(id, 1, at - 1)
  digest = substr(id, at + 8)
  if (length(digest) != 64 || digest !~ /^[0-9a-f]+$/) return 0
  return versioned ~ /^[a-z0-9]+(-[a-z0-9]+)*-v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$/
}
'

HTML_AWK='
function html_start(s, previous_blank,    t, name) {
  if (s !~ /^ ? ? ?</) return ""
  t = tolower(s)
  sub(/^ +/, "", t)
  if (t ~ /^<(pre|script|style|textarea)([ \t>]|$)/) return "raw"
  if (t ~ /^<!--/) return "comment"
  if (t ~ /^<\?/) return "instruction"
  if (t ~ /^<!\[cdata\[/) return "cdata"
  if (t ~ /^<![a-z]/) return "declaration"
  if (match(t, /^<\/?[a-z][a-z0-9-]*/)) {
    name = substr(t, 1, RLENGTH)
    sub(/^<\/?/, "", name)
    if (substr(t, RLENGTH + 1) ~ /^([ \t>]|\/>|$)/ && index(HTML_BLOCK_TAGS, " " name " ") > 0) return "blank"
  }
  if (previous_blank && t ~ /^(<[a-z][a-z0-9-]*([ \t][^<>]*)?\/?>|<\/[a-z][a-z0-9-]*[ \t]*>)[ \t]*$/) return "blank"
  return ""
}
function html_end(kind, s,    t) {
  t = tolower(s)
  if (kind == "raw") return t ~ /<\/(pre|script|style|textarea)>/
  if (kind == "comment") return index(t, "-->") > 0
  if (kind == "instruction") return index(t, "?>") > 0
  if (kind == "cdata") return index(t, "]]>") > 0
  if (kind == "declaration") return index(t, ">") > 0
  return 0
}
BEGIN {
  HTML_BLOCK_TAGS = " address article aside base basefont blockquote body caption center col colgroup dd details dialog dir div dl dt fieldset figcaption figure footer form frame frameset h1 h2 h3 h4 h5 h6 head header hr html iframe legend li link main menu menuitem nav noframes ol optgroup option p param search section summary table tbody td tfoot th thead title tr track ul "
  previous_blank = 1
}
'

scan_anchors() {
  awk -v tab="	" "$FENCE_AWK$VALID_ID_AWK$HTML_AWK"'
    { line = normalized($0) }
    pending != "" {
      if (open_char == "" && html_kind == "" && heading_level(line) > 0) { print "ANCHOR" tab pending_line tab pending tab FNR; anchors++ }
      else print "UNHEADED" tab pending_line tab pending
      pending = ""
    }
    track_fence(line) { previous_blank = 0; next }
    open_char != "" { next }
    html_kind != "" {
      if (html_kind == "blank" && line ~ /^[ \t]*$/) { html_kind = ""; previous_blank = 1; next }
      if (heading_level(line) > 0) html_findings = html_findings "HTMLHEADING" tab FNR "\n"
      if (is_anchor_line(line)) html_findings = html_findings "HTMLANCHOR" tab FNR "\n"
      if (html_end(html_kind, line)) html_kind = ""
      next
    }
    line ~ /^[ \t]*<a[ \t]+(name|id)[ \t]*=/ {
      id = line
      if (is_anchor_line(line)) {
        sub(/^<a name="/, "", id)
        sub(/"><\/a>$/, "", id)
        if (valid_id(id)) { pending = id; pending_line = FNR; next }
      }
      print "MALFORMED" tab FNR tab line
    }
    {
      html_kind = html_start(line, previous_blank)
      if (html_kind != "" && html_kind != "blank" && html_end(html_kind, substr(line, index(line, "<") + 2))) html_kind = ""
      previous_blank = line ~ /^[ \t]*$/
    }
    END {
      if (pending != "") print "UNHEADED" tab pending_line tab pending
      if (open_char != "") print "UNCLOSED" tab open_line
      if (anchors > 0) printf "%s", html_findings
    }
  ' "$1"
}

scan_pointers() {
  awk -v tab="	" "$VALID_ID_AWK"'
    function emit(target, id) {
      sub(/[.,]+$/, "", id)
      if (id ~ /^line=/) return
      if (valid_id(id)) print "POINTER" tab FNR tab target tab id
      else print "MALFORMED" tab FNR tab target "#" id
    }
    {
      rest = $0
      while (match(rest, /smith-axiom-[a-z0-9-]+\/SKILL\.md#[A-Za-z0-9._=,-]+/)) {
        before = RSTART > 1 ? substr(rest, RSTART - 1, 1) : ""
        found = substr(rest, RSTART, RLENGTH)
        rest = substr(rest, RSTART + RLENGTH)
        if (before ~ /[A-Za-z0-9_.-]/) continue
        emit(substr(found, 1, index(found, "#") - 1), substr(found, index(found, "#") + 1))
      }
      rest = $0
      while (match(rest, /@[A-Za-z0-9._-]+\/SKILL\.md#[A-Za-z0-9._-]+/)) {
        found = substr(rest, RSTART + 1, RLENGTH - 1)
        rest = substr(rest, RSTART + RLENGTH)
        target = substr(found, 1, index(found, "#") - 1)
        id = substr(found, index(found, "#") + 1)
        if (target ~ /^smith-axiom-/ || index(id, "-sha256-") == 0) continue
        emit(target, id)
      }
      line = $0
      gsub("[ \t`\"\047()<>|{}]", " ", line)
      gsub(/\[/, " ", line)
      gsub(/\]/, " ", line)
      count = split(line, fields, " ")
      for (i = 1; i <= count; i++) {
        field = fields[i]
        sub(/^@/, "", field)
        sub(/[.,;:!?]+$/, "", field)
        at = index(field, ".md#")
        if (at == 0) continue
        target = substr(field, 1, at + 2)
        id = substr(field, at + 4)
        if (target !~ /^[A-Za-z0-9._][A-Za-z0-9._+\/-]*\.md$/ || index(id, "-sha256-") == 0) continue
        print (valid_id(id) ? "DOCREF" : "BADDOC") tab FNR tab target tab id
      }
    }
  ' "$1"
}

report() {
  echo "verify-anchors: $1:$2: $3"
  PROBLEMS=$((PROBLEMS + 1))
}

report_file() {
  echo "verify-anchors: $1: $2"
  PROBLEMS=$((PROBLEMS + 1))
}

on_always_loaded_line() {
  [ -f "$ROOT/AGENTS.md" ] || return 1
  sed -n 's/^\*\*Always loaded:\*\*//p' "$ROOT/AGENTS.md" | tr ',' '\n' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//' | grep -qxF "@$1"
}

verify_file_anchors() {
  if [ ! -r "$ROOT/$1" ] || ! scan_anchors "$ROOT/$1" > "$WORK/anchors" 2>/dev/null; then
    report_file "$1" "cannot be read"
    printf '%s\n' "$1" >> "$WORK/unreadable"
    return
  fi
  file_anchors=0
  first_anchor_line=1
  while IFS="	" read -r kind line id heading; do
    case "$kind" in
      MALFORMED)
        report "$1" "$line" "malformed anchor, expected <a name=\"«label»-v«MAJOR».«MINOR».«PATCH»-sha256-«64 lowercase hex»\"></a>: $id"
        continue
        ;;
      UNHEADED)
        report "$1" "$line" "anchor $id is not directly above a heading"
        continue
        ;;
      UNCLOSED)
        report "$1" "$line" "a code fence opened here is never closed, so the rest of the file is not checked"
        continue
        ;;
      HTMLHEADING)
        report "$1" "$line" "a heading-like line inside an HTML comment or HTML block, where a reader sees no heading but the check would end a section; move it out of the HTML or indent it"
        continue
        ;;
      HTMLANCHOR)
        report "$1" "$line" "an anchor-shaped line inside an HTML comment or HTML block, which the section hash leaves out although a reader of the raw file sees it; move it out of the HTML"
        continue
        ;;
    esac
    ANCHORS=$((ANCHORS + 1))
    [ "$file_anchors" = 0 ] && first_anchor_line="$line"
    file_anchors=$((file_anchors + 1))
    if cut -f2 "$WORK/anchor-index" | grep -qxF "$id"; then
      report "$1" "$line" "duplicate anchor $id"
    fi
    printf '%s\t%s\n' "$1" "$id" >> "$WORK/anchor-index"
    case "$1" in
      smith-axiom-*/*/*) report "$1" "$line" "anchor $id is outside a smith-axiom-* skill's SKILL.md and the docs/ folder" ;;
      smith-axiom-*/SKILL.md | docs/*.md) ;;
      *) report "$1" "$line" "anchor $id is outside a smith-axiom-* skill's SKILL.md and the docs/ folder" ;;
    esac
    actual="$(section_hash "$ROOT/$1" "$heading")" || stop "could not hash the section of $1 whose heading is on line $heading"
    if [ "$actual" != "${id##*-sha256-}" ]; then
      report "$1" "$line" "anchor $id does not match its section, whose SHA-256 is $actual"
    fi
  done < "$WORK/anchors"
  case "$1" in
    smith-axiom-*/*/*) ;;
    smith-axiom-*/SKILL.md)
      if [ "$file_anchors" = 0 ]; then
        report_file "$1" "a smith-axiom-* skill that holds no anchor"
      else
        on_always_loaded_line "$1" || report "$1" "$first_anchor_line" "holds anchors but is not on the \"Always loaded\" line of AGENTS.md"
        [ "$SIGNATURES" = 0 ] || verify_signature "$1"
      fi
      ;;
  esac
}

stop() {
  echo "verify-anchors: $1" >&2
  exit 2
}

verify_signature() {
  shallow="$(git -C "$ROOT" rev-parse --is-shallow-repository 2>&1)" ||
    stop "git could not tell whether $ROOT is a shallow clone: $shallow"
  case "$shallow" in
    false) ;;
    true) stop "$ROOT is a shallow clone, so the commit that last changed $1 may be missing; fetch the full history (git fetch --unshallow) to verify signatures" ;;
    *) stop "git answered '$shallow' when asked whether $ROOT is a shallow clone; expected true or false" ;;
  esac
  commit=
  if git -C "$ROOT" rev-parse --verify --quiet HEAD >/dev/null; then
    commit="$(git -C "$ROOT" log -1 --format=%H -- "$1")" || stop "git could not read the history of $1"
  fi
  if [ -z "$commit" ]; then
    report_file "$1" "holds anchors but was never committed, so its signature cannot be verified until it is committed"
    return
  fi
  if [ "$COMMITTED" = 1 ] && ! git -C "$ROOT" diff --quiet HEAD -- "$1"; then
    report_file "$1" "has uncommitted changes, unverifiable until committed"
    return
  fi
  if on_a_remote "$commit"; then
    verify_on_github "$1" "$commit"
  else
    verify_locally "$1" "$commit"
  fi
}

on_a_remote() {
  remote_ref="$(git -C "$ROOT" for-each-ref --count=1 --contains "$1" --format='%(refname)' refs/remotes 2> "$WORK/git-errors")" ||
    stop "git could not tell whether a remote holds commit $1: $(cat "$WORK/git-errors")"
  [ -n "$remote_ref" ]
}

trusted_repository() {
  if [ -z "$TRUSTED_REPOSITORY" ]; then
    if [ -n "$GITHUB_REPOSITORY" ]; then
      TRUSTED_REPOSITORY="$GITHUB_REPOSITORY"
    else
      TRUSTED_REPOSITORY="$(cd "$ROOT" && gh repo set-default --view 2> "$WORK/gh-errors")" || TRUSTED_REPOSITORY=
      [ -n "$TRUSTED_REPOSITORY" ] ||
        stop "cannot verify commit $1: no trusted repository; set GITHUB_REPOSITORY or name one with gh repo set-default ($(cat "$WORK/gh-errors"))"
    fi
  fi
  case "$TRUSTED_REPOSITORY" in
    */*/* | /* | */ | *[!A-Za-z0-9._/-]*) stop "cannot verify commit $1: the trusted repository '$TRUSTED_REPOSITORY' is not OWNER/REPO" ;;
    */*) ;;
    *) stop "cannot verify commit $1: the trusted repository '$TRUSTED_REPOSITORY' is not OWNER/REPO" ;;
  esac
}

github_login() {
  case "$2" in
    '' | *[!A-Za-z0-9-]*) stop "cannot verify commit $1: GitHub named the account '$2'" ;;
  esac
}

role_on_trusted_repository() {
  github_login "$1" "$2"
  role="$(gh api "repos/$TRUSTED_REPOSITORY/collaborators/$2/permission" --jq '.role_name | if . == null then "" else tostring end' 2> "$WORK/gh-errors")" ||
    stop "cannot verify commit $1: the role of $2 on $TRUSTED_REPOSITORY cannot be read: $(cat "$WORK/gh-errors")"
  [ -n "$role" ] || stop "cannot verify commit $1: the role of $2 on $TRUSTED_REPOSITORY cannot be read: GitHub gave no role_name"
  printf '%s\n' "$role"
}

judge_role() {
  role="$(role_on_trusted_repository "$2" "$4")" || exit 2
  case "$role" in
    maintain | admin) return ;;
  esac
  report_file "$1" "last changed by pushed commit $2, signed by $3, whose role on $TRUSTED_REPOSITORY is $role; only maintain or admin count"
}

merger_of_web_flow_commit() {
  pull="$(gh api "repos/$TRUSTED_REPOSITORY/commits/$2/pulls" --jq '[.[] | select(.merged_at != null) | .number | tostring] | if length == 0 then "" else first end' 2> "$WORK/gh-errors")" ||
    stop "cannot verify commit $2: its pull requests in $TRUSTED_REPOSITORY cannot be listed: $(cat "$WORK/gh-errors")"
  if [ -z "$pull" ]; then
    report_file "$1" "last changed by pushed commit $2, signed by web-flow, which no merged pull request in $TRUSTED_REPOSITORY holds"
    return 1
  fi
  merger="$(gh api "repos/$TRUSTED_REPOSITORY/pulls/$pull" --jq 'if .merged_by == null or .merged_by.login == null then "" else .merged_by.login end' 2> "$WORK/gh-errors")" ||
    stop "cannot verify commit $2: pull request $pull in $TRUSTED_REPOSITORY cannot be read: $(cat "$WORK/gh-errors")"
  if [ -z "$merger" ]; then
    report_file "$1" "last changed by pushed commit $2, signed by web-flow for pull request $pull, which names no merged_by account"
    return 1
  fi
}

verify_on_github() {
  command -v gh >/dev/null 2>&1 || stop "cannot verify commit $2: gh is not installed"
  trusted_repository "$2"
  if ! answer="$(gh api "repos/$TRUSTED_REPOSITORY/commits/$2" --jq '[.commit.verification.verified, .committer.login] | map(if . == null then "" else tostring end) | join("|")' 2> "$WORK/gh-errors")"; then
    if grep -q "No commit found for SHA.*(HTTP 422)" "$WORK/gh-errors"; then
      report_file "$1" "last changed by commit $2, which is on a remote but not in the trusted repository $TRUSTED_REPOSITORY"
      return
    fi
    stop "cannot verify commit $2 on GitHub: $(cat "$WORK/gh-errors")"
  fi
  IFS="|" read -r verified committer <<ANSWER
$answer
ANSWER
  case "$verified" in
    true) ;;
    false) report_file "$1" "last changed by pushed commit $2, which GitHub does not verify"; return ;;
    *) stop "cannot verify commit $2: GitHub answered '$answer'" ;;
  esac
  case "$committer" in
    '') report_file "$1" "last changed by pushed commit $2, signed by no GitHub account" ;;
    web-flow) merger_of_web_flow_commit "$1" "$2" && judge_role "$1" "$2" "web-flow for pull request $pull merged by $merger" "$merger" ;;
    *) judge_role "$1" "$2" "$committer" "$committer" ;;
  esac
}

verify_locally() {
  gpg_program="$(git -C "$ROOT" config gpg.program || echo gpg)"
  command -v "$gpg_program" >/dev/null 2>&1 || stop "cannot verify commit $2: $gpg_program is not installed"
  signature="$(git -C "$ROOT" log -1 --format=%G? "$2")"
  [ "$signature" = G ] || report_file "$1" "last changed by unpushed commit $2, whose signature git reports as $signature; only G counts"
}

skill_target() {
  case "$1" in
    */SKILL.md) ;;
    *) return 1 ;;
  esac
  case "${1%/SKILL.md}" in
    */*) return 1 ;;
  esac
  [ -f "$ROOT/$1" ]
}

in_skill() {
  case "$1" in
    */*) [ -f "$ROOT/${1%%/*}/SKILL.md" ] ;;
    *) return 1 ;;
  esac
}

verify_file_pointers() {
  grep -qxF "$1" "$WORK/unreadable" && return
  scan_pointers "$ROOT/$1" > "$WORK/pointers" || stop "could not scan the pointers of $1"
  first_pointer_line="$(awk -F "	" '$1 == "POINTER" { print $2; exit }' "$WORK/pointers")"
  if [ -n "$first_pointer_line" ]; then
    notice_lines="$(grep -nxF "$POINTER_NOTICE" "$ROOT/$1" | cut -d: -f1)"
    if [ "$(printf '%s\n' "$notice_lines" | grep -c .)" != 1 ] || [ "$notice_lines" -gt "$first_pointer_line" ]; then
      report "$1" "$first_pointer_line" "a file with pointers needs the pointer notice line once, above its first pointer: $POINTER_NOTICE"
    fi
  fi
  while IFS="	" read -r kind line target id; do
    if [ "$kind" = MALFORMED ]; then
      report "$1" "$line" "malformed pointer, expected @«skill»/SKILL.md#«label»-v«MAJOR».«MINOR».«PATCH»-sha256-«64 lowercase hex»: $target"
      continue
    fi
    if [ "$kind" = BADDOC ] || [ "$kind" = DOCREF ]; then
      skill_target "$target" && continue
    fi
    if [ "$kind" = BADDOC ]; then
      report "$1" "$line" "malformed document reference, expected «path»#«label»-v«MAJOR».«MINOR».«PATCH»-sha256-«64 lowercase hex»: $target#$id"
      continue
    fi
    POINTERS=$((POINTERS + 1))
    if [ "$kind" = DOCREF ]; then
      if in_skill "$1"; then
        report "$1" "$line" "a skill file holds the document reference $target#$id; a skill cites only anchors of smith-axiom-* skills"
      elif ! grep -qxF "$target	$id" "$WORK/anchor-index"; then
        report "$1" "$line" "document reference $target lacks the anchor $id"
      fi
      continue
    fi
    case "$target" in
      smith-axiom-*/SKILL.md) ;;
      *)
        report "$1" "$line" "pointer target $target is not a smith-axiom-* skill"
        continue
        ;;
    esac
    if ! grep -qxF "$target	$id" "$WORK/anchor-index"; then
      report "$1" "$line" "pointer target $target lacks the anchor $id"
    fi
  done < "$WORK/pointers"
}

tracked_markdown() {
  git -C "$ROOT" ls-files -z -- '*.md' > "$WORK/listed-z" 2> "$WORK/listed-errors" || {
    echo "verify-anchors: could not list the tracked files of $ROOT: $(cat "$WORK/listed-errors")" >&2
    exit 2
  }
  tr '\n\000' '\001\n' < "$WORK/listed-z" > "$WORK/listed"
  : > "$WORK/line-break-names"
  while IFS= read -r path; do
    case "$path" in
      *"$LINE_BREAK_MARK"*) printf '%s\n' "$path" | tr '\001' '?' >> "$WORK/line-break-names" ;;
      *) if [ -f "$ROOT/$path" ] && [ ! -L "$ROOT/$path" ]; then printf '%s\n' "$path"; fi ;;
    esac
  done < "$WORK/listed"
}

verify_repository() {
  ROOT="$(cd "$1" 2>/dev/null && git rev-parse --show-toplevel 2>/dev/null)" || {
    echo "verify-anchors: $1 is not inside a git checkout" >&2
    exit 2
  }
  tracked_markdown > "$WORK/files"
  : > "$WORK/anchor-index"
  : > "$WORK/unreadable"
  PROBLEMS=0
  ANCHORS=0
  POINTERS=0
  [ -s "$WORK/files" ] || [ -s "$WORK/line-break-names" ] || report_file "$ROOT" "no tracked Markdown files to check"
  while IFS= read -r name; do
    report_file "$name" "a tracked Markdown file whose name holds a line break (shown as ?) cannot be checked; rename it"
  done < "$WORK/line-break-names"
  while IFS= read -r path; do
    verify_file_anchors "$path"
  done < "$WORK/files"
  while IFS= read -r path; do
    verify_file_pointers "$path"
  done < "$WORK/files"
  echo "verify-anchors: $ANCHORS anchors and $POINTERS pointers checked, $PROBLEMS problems"
  [ "$PROBLEMS" = 0 ]
}

WORK="$(mktemp -d "${TMPDIR:-/tmp}/verify-anchors.XXXXXX")" || exit 2
trap 'exit 2' HUP INT TERM
SIGNATURES=0
COMMITTED=0
TRUSTED_REPOSITORY=
while :; do
  case "$1" in
    --signatures) SIGNATURES=1 ;;
    --committed) COMMITTED=1 ;;
    *) break ;;
  esac
  shift
done
[ "$COMMITTED" = 0 ] || [ "$SIGNATURES" = 1 ] || usage
case "$1" in
  --help)
    [ "$#" = 1 ] && [ "$SIGNATURES" = 0 ] || usage
    help
    ;;
  --hash)
    [ "$#" = 3 ] || usage
    [ -f "$2" ] || { echo "verify-anchors: no such file: $2" >&2; exit 2; }
    case "$3" in '' | *[!0-9]*) usage ;; esac
    pick_sha256
    section_hash "$2" "$3" || {
      echo "verify-anchors: line $3 of $2 is not a Markdown heading" >&2
      exit 2
    }
    ;;
  -*) usage ;;
  *)
    [ "$#" -le 1 ] || usage
    pick_sha256
    verify_repository "${1:-.}"
    ;;
esac
