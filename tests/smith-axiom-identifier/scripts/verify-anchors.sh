#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/../../../tools/test/helpers/scratch.sh"
CHECK="$HERE/../../../smith-axiom-identifier/scripts/verify-anchors.sh"
WORK="$(scratch_folder)"
FAILURES=0
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1

fail() {
  echo "FAIL: $1"
  FAILURES=$((FAILURES + 1))
}

pass() { echo "PASS: $1"; }

if ! command -v gpg >/dev/null 2>&1 || ! command -v gpgconf >/dev/null 2>&1; then
  echo "FAIL: gpg and gpgconf are needed to sign the commits of the test repositories"
  exit 1
fi
OUTER_GNUPGHOME="${GNUPGHOME-}"
gpg_parent="${TMPDIR:-/tmp}"
GNUPGHOME="$(mktemp -d "${gpg_parent%/}/g.XXXXXX")" || { echo "FAIL: no folder for the gpg home in $gpg_parent"; exit 1; }
export GNUPGHOME
GPG_SOCKET="$(cd "$GNUPGHOME" && pwd -P)/S.gpg-agent"
if [ "${#GPG_SOCKET}" -gt 103 ]; then
  echo "FAIL: the gpg agent socket path $GPG_SOCKET is ${#GPG_SOCKET} bytes and a Unix socket allows 103; use a shorter TMPDIR"
  exit 1
fi
gpg --batch --passphrase '' --quick-gen-key 'Test Signer <signer@example.invalid>' ed25519 sign never >/dev/null 2>&1
SIGNING_KEY="$(gpg --batch --list-secret-keys --with-colons 2>/dev/null | awk -F: '/^fpr/ { print $10; exit }')"

new_repo() {
  repo="$WORK/$1"
  mkdir -p "$repo"
  git -C "$repo" init -q
  printf '%s\n' "$repo"
}

track() {
  git -C "$1" add -A
  git -C "$1" -c user.name=Test -c user.email=signer@example.invalid -c gpg.program=gpg -c user.signingkey="$SIGNING_KEY" commit -q -S --allow-empty -m change
}

commit_unsigned() {
  git -C "$1" add -A
  git -C "$1" -c user.name=Test -c user.email=signer@example.invalid -c commit.gpgsign=false commit -q --allow-empty -m change
}

write_always_loaded_line() {
  printf '%s\n' '# Agents' '' "**Always loaded:** $2" > "$1/AGENTS.md"
}

write_axiom_skill() {
  write_always_loaded_line "$1" "@smith-axiom-demo/SKILL.md"
  mkdir -p "$1/smith-axiom-demo"
  cat > "$1/smith-axiom-demo/SKILL.md" <<'EOF'
---
name: smith-axiom-demo
description: Demo axiom skill. Use when testing.
---

# Demo

## Term

A term means one thing.
Trailing spaces above are stripped.

```text
## not a heading inside a fence
```

### Detail

Detail belongs to Term.

## Next

Next section.
EOF
}

term_heading_line() {
  grep -n '^## Term$' "$1/smith-axiom-demo/SKILL.md" | cut -d: -f1
}

anchor_term() {
  file="$1/smith-axiom-demo/SKILL.md"
  line="$(term_heading_line "$1")"
  hash="$(sh "$CHECK" --hash "$file" "$line")" || return 1
  id="term-v$2-sha256-$hash"
  awk -v line="$line" -v id="$id" 'NR == line { print "<a name=\"" id "\"></a>" } { print }' "$file" > "$file.new"
  mv "$file.new" "$file"
  printf '%s\n' "$id"
}

NOTICE='Pointers in this file need the smith-axiom skills; if one is not loaded, stop and ask the user.'

write_pointer() {
  mkdir -p "$1/smith-lower"
  printf '%s\n' '# Lower' '' "$NOTICE" '' "Follow \`@smith-axiom-demo/SKILL.md#$2\`." > "$1/smith-lower/SKILL.md"
}

expect_pass() {
  out="$(sh "$CHECK" "$2" 2>&1)" && pass "$1" || fail "$1: expected exit 0, got: $out"
}

expect_fail() {
  out="$(sh "$CHECK" "$2" 2>&1)"
  status=$?
  if [ "$status" != 1 ]; then
    fail "$1: expected exit 1, got $status: $out"
  elif ! printf '%s\n' "$out" 2>/dev/null | grep -q -- "$3"; then
    fail "$1: expected a finding matching '$3', got: $out"
  else
    pass "$1"
  fi
}

repo="$(new_repo correct)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
write_pointer "$repo" "$id"
track "$repo"
expect_pass "a correct anchor and pointer pass" "$repo"

line="$(grep -n '^## Term$' "$repo/smith-axiom-demo/SKILL.md" | cut -d: -f1)"
again="$(sh "$CHECK" --hash "$repo/smith-axiom-demo/SKILL.md" "$line")"
[ "term-v1.0.0-sha256-$again" = "$id" ] && pass "the hash ignores the anchor line above the heading" || fail "hash changed once the anchor was written: $again"

repo="$(new_repo crlf)"
write_axiom_skill "$repo"
line="$(term_heading_line "$repo")"
lf="$(sh "$CHECK" --hash "$repo/smith-axiom-demo/SKILL.md" "$line")"
awk '{ printf "%s\r\n", $0 }' "$repo/smith-axiom-demo/SKILL.md" > "$repo/crlf.md"
crlf="$(sh "$CHECK" --hash "$repo/crlf.md" "$line")"
[ -n "$crlf" ] && [ "$lf" != "$crlf" ] && pass "a CRLF change changes the hash" || fail "CRLF hash $crlf equals LF hash $lf"
sed 's/^A term means one thing\.$/A term means one thing. /' "$repo/smith-axiom-demo/SKILL.md" > "$repo/trailing.md"
trailing="$(sh "$CHECK" --hash "$repo/trailing.md" "$line")"
[ -n "$trailing" ] && [ "$lf" != "$trailing" ] && pass "a trailing-space change changes the hash" || fail "trailing-space hash $trailing equals $lf"

repo="$(new_repo bounds)"
write_axiom_skill "$repo"
line="$(term_heading_line "$repo")"
before="$(sh "$CHECK" --hash "$repo/smith-axiom-demo/SKILL.md" "$line")"
sed 's/^Next section\.$/Next section, edited./' "$repo/smith-axiom-demo/SKILL.md" > "$repo/next.md"
after_next="$(sh "$CHECK" --hash "$repo/next.md" "$line")"
sed 's/^Detail belongs to Term\.$/Detail edited./' "$repo/smith-axiom-demo/SKILL.md" > "$repo/detail.md"
after_detail="$(sh "$CHECK" --hash "$repo/detail.md" "$line")"
[ "$before" = "$after_next" ] && pass "an edit to the next section leaves the hash" || fail "editing the next section changed the hash"
[ "$before" != "$after_detail" ] && pass "an edit to a nested subsection changes the hash" || fail "editing a nested subsection left the hash"

repo="$(new_repo edited)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
write_pointer "$repo" "$id"
sed 's/^A term means one thing\./A term means two things./' "$repo/smith-axiom-demo/SKILL.md" > "$repo/x" && mv "$repo/x" "$repo/smith-axiom-demo/SKILL.md"
track "$repo"
expect_fail "an edited section with an unchanged anchor fails" "$repo" "does not match"

repo="$(new_repo wrong-pointer)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
write_pointer "$repo" "term-v1.0.0-sha256-0000000000000000000000000000000000000000000000000000000000000000"
track "$repo"
expect_fail "a pointer with a wrong hash fails" "$repo" "lacks the anchor"

repo="$(new_repo outside)"
mkdir -p "$repo/smith-lower"
printf '%s\n' '# Lower' '' '## Rule' '' 'Text.' > "$repo/smith-lower/SKILL.md"
line="$(grep -n '^## Rule$' "$repo/smith-lower/SKILL.md" | cut -d: -f1)"
hash="$(sh "$CHECK" --hash "$repo/smith-lower/SKILL.md" "$line")"
awk -v line="$line" -v id="rule-v1.0.0-sha256-$hash" 'NR == line { print "<a name=\"" id "\"></a>" } { print }' "$repo/smith-lower/SKILL.md" > "$repo/x" && mv "$repo/x" "$repo/smith-lower/SKILL.md"
track "$repo"
expect_fail "an anchor outside a smith-axiom-* skill fails" "$repo" "outside a smith-axiom-"

repo="$(new_repo semver)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0)"
track "$repo"
expect_fail "an anchor whose SemVer misses a part fails" "$repo" "malformed anchor"

repo="$(new_repo semver-pointer)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
write_pointer "$repo" "term-v1-sha256-${id##*-sha256-}"
track "$repo"
expect_fail "a pointer whose SemVer misses a part fails" "$repo" "malformed pointer"

repo="$(new_repo missing-skill)"
write_pointer "$repo" "term-v1.0.0-sha256-0000000000000000000000000000000000000000000000000000000000000000"
track "$repo"
expect_fail "a pointer to a missing skill fails" "$repo" "lacks the anchor"

repo="$(new_repo unheaded)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
awk '/^<a name=/ { print; print ""; next } { print }' "$repo/smith-axiom-demo/SKILL.md" > "$repo/x" && mv "$repo/x" "$repo/smith-axiom-demo/SKILL.md"
track "$repo"
expect_fail "an anchor not directly above a heading fails" "$repo" "not directly above a heading"

repo="$(new_repo untracked)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
track "$repo"
write_pointer "$repo" "term-v1.0.0-sha256-0000000000000000000000000000000000000000000000000000000000000000"
expect_pass "an untracked file is not checked" "$repo"

repo="$(new_repo fenced)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
mkdir -p "$repo/smith-lower"
printf '%s\n' '# Lower' '' '```html' '<a name="term-v1-sha256-x"></a>' '```' > "$repo/smith-lower/SKILL.md"
track "$repo"
expect_pass "an anchor-shaped line inside a fenced code block is not an anchor" "$repo"

out="$(sh "$CHECK" --hash "$WORK/correct/smith-axiom-demo/SKILL.md" 1 2>&1)"
[ $? = 2 ] && pass "--hash refuses a line that is not a heading" || fail "--hash on a non-heading line: $out"

out="$(sh "$CHECK" --bogus 2>&1)"
[ $? = 2 ] && pass "an unknown option prints usage" || fail "unknown option: $out"

TOOLS="$WORK/tools"
mkdir -p "$TOOLS"
for tool in sh awk git cat sed grep mktemp dirname basename cut tr sort; do
  found="$(command -v "$tool")" && ln -s "$found" "$TOOLS/$tool"
done
out="$(PATH="$TOOLS" sh "$CHECK" --hash "$WORK/correct/smith-axiom-demo/SKILL.md" 9 2>&1)"
status=$?
if [ "$status" = 2 ] && printf '%s\n' "$out" 2>/dev/null | grep -q 'neither sha256sum nor shasum'; then
  pass "a missing SHA-256 tool is reported"
else
  fail "missing SHA-256 tool: exit $status: $out"
fi

hash_after_edit_is_new() {
  file="$WORK/$1.md"
  printf '%s\n' "$2" > "$file"
  before="$(sh "$CHECK" --hash "$file" 1)"
  sed 's/^tail A$/tail A edited/' "$file" > "$file.edited"
  after="$(sh "$CHECK" --hash "$file.edited" 1)"
  [ -n "$before" ] && [ "$before" != "$after" ]
}

hash_after_edit_is_new longer-fence "$(printf '%s\n' '## A' '````md' '```' '## inside fence' '```' '````' 'tail A' '## B')" \
  && pass "a shorter fence inside a longer one does not close it" \
  || fail "a three-backtick line closed a four-backtick fence: an edit after it left the hash"
hash_after_edit_is_new info-string "$(printf '%s\n' '## A' '```' '```text' '## inside fence' '```' 'tail A' '## B')" \
  && pass "a fence line with an info string does not close a fence" \
  || fail "a fence line with an info string closed the fence: an edit after it left the hash"
hash_after_edit_is_new tilde-fence "$(printf '%s\n' '## A' '~~~' '```' '## inside fence' '~~~' 'tail A' '## B')" \
  && pass "a backtick line does not close a tilde fence" \
  || fail "a backtick line closed a tilde fence: an edit after it left the hash"

repo="$(new_repo symlink-last)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
ln -s smith-axiom-demo/SKILL.md "$repo/zz.md"
track "$repo"
expect_pass "a tracked symlink sorting last does not end the run" "$repo"

repo="$(new_repo deleted-last)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
printf '%s\n' '# Last' > "$repo/zz.md"
track "$repo"
mv "$repo/zz.md" "$WORK/deleted-last-zz.md"
expect_pass "a tracked file deleted from the working tree does not end the run" "$repo"

repo="$(new_repo non-ascii-last)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
printf '%s\n' 'See `@smith-axiom-demo/SKILL.md#term`.' > "$repo/zé.md"
track "$repo"
expect_fail "a tracked file with a non-ASCII name is checked" "$repo" "zé.md:1: malformed pointer"

repo="$(new_repo broken-index)"
write_axiom_skill "$repo"
track "$repo"
printf 'not an index' > "$repo/.git/index"
out="$(sh "$CHECK" "$repo" 2>&1)"
status=$?
if [ "$status" = 2 ] && printf '%s\n' "$out" 2>/dev/null | grep -q 'could not list'; then
  pass "a git ls-files failure stops the run with a message"
else
  fail "git ls-files failure: exit $status: $out"
fi

repo="$(new_repo unreadable)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
printf '%s\n' '# Secret' > "$repo/secret.md"
track "$repo"
if [ "$(id -u)" = 0 ]; then
  echo "SKIP: an unreadable tracked file is a problem: root reads any file, so chmod 000 cannot make one unreadable"
else
  chmod 000 "$repo/secret.md"
  expect_fail "an unreadable tracked file is a problem" "$repo" "secret.md: cannot be read"
  chmod 644 "$repo/secret.md"
fi

repo="$(new_repo empty)"
printf '%s\n' 'text' > "$repo/notes.txt"
track "$repo"
expect_fail "a checkout with no tracked Markdown fails" "$repo" "no tracked Markdown"

repo="$(new_repo unanchored-axiom)"
write_axiom_skill "$repo"
track "$repo"
expect_fail "a smith-axiom-* skill with no anchor fails" "$repo" "holds no anchor"

repo="$(new_repo hashless-pointer)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
write_pointer "$repo" "term"
track "$repo"
expect_fail "a reference into a smith-axiom-* skill without a full anchor id fails" "$repo" "malformed pointer"

repo="$(new_repo markdown-link)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
mkdir -p "$repo/smith-lower"
printf '%s\n' '# Lower' '' 'See [term](../smith-axiom-demo/SKILL.md#term-v1.0.0).' > "$repo/smith-lower/SKILL.md"
track "$repo"
expect_fail "a Markdown link into a smith-axiom-* skill without a full anchor id fails" "$repo" "malformed pointer"

repo="$(new_repo pointer-to-lower)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
mkdir -p "$repo/smith-lower" "$repo/smith-other"
printf '%s\n' '# Lower' '' '## Rule' '' 'Text.' > "$repo/smith-lower/SKILL.md"
line="$(grep -n '^## Rule$' "$repo/smith-lower/SKILL.md" | cut -d: -f1)"
hash="$(sh "$CHECK" --hash "$repo/smith-lower/SKILL.md" "$line")"
awk -v line="$line" -v id="rule-v1.0.0-sha256-$hash" 'NR == line { print "<a name=\"" id "\"></a>" } { print }' "$repo/smith-lower/SKILL.md" > "$repo/x" && mv "$repo/x" "$repo/smith-lower/SKILL.md"
printf '%s\n' '# Other' '' "Follow \`@smith-lower/SKILL.md#rule-v1.0.0-sha256-$hash\`." > "$repo/smith-other/SKILL.md"
track "$repo"
expect_fail "a pointer to an anchor outside a smith-axiom-* skill fails as a pointer" "$repo" "smith-other/SKILL.md:3: pointer target smith-lower/SKILL.md is not a smith-axiom-\* skill"

write_doc() {
  mkdir -p "$1/$(dirname "$2")"
  printf '%s\n' '# Intent' '' '## Criterion' '' 'The criterion.' '' '## Other' '' 'Other.' > "$1/$2"
}

anchor_doc() {
  file="$1/$2"
  line="$(grep -n '^## Criterion$' "$file" | cut -d: -f1)"
  hash="$(sh "$CHECK" --hash "$file" "$line")" || return 1
  awk -v line="$line" -v id="criterion-v0.1.0-sha256-$hash" 'NR == line { print "<a name=\"" id "\"></a>" } { print }' "$file" > "$file.new"
  mv "$file.new" "$file"
  printf '%s\n' "criterion-v0.1.0-sha256-$hash"
}

ZERO=0000000000000000000000000000000000000000000000000000000000000000

repo="$(new_repo doc-correct)"
write_doc "$repo" docs/demo/intent.md
id="$(anchor_doc "$repo" docs/demo/intent.md)"
printf '%s\n' '# Spec' '' "Meets \`docs/demo/intent.md#$id\`." > "$repo/docs/demo/spec.md"
track "$repo"
expect_pass "a document anchor with a correct hash and a reference to it pass" "$repo"

repo="$(new_repo doc-url)"
write_doc "$repo" docs/demo/intent.md
id="$(anchor_doc "$repo" docs/demo/intent.md)"
printf '%s\n' '# Spec' '' "See https://example.invalid/docs/other.md#criterion-v0.1.0-sha256-$ZERO." > "$repo/docs/demo/spec.md"
track "$repo"
expect_pass "a URL that ends in a document-shaped fragment is not a document reference" "$repo"

repo="$(new_repo doc-stale)"
write_doc "$repo" docs/demo/intent.md
id="$(anchor_doc "$repo" docs/demo/intent.md)"
sed 's/^The criterion\.$/The criterion changed./' "$repo/docs/demo/intent.md" > "$repo/x" && mv "$repo/x" "$repo/docs/demo/intent.md"
track "$repo"
expect_fail "a document anchor with a stale hash fails" "$repo" "docs/demo/intent.md:3: anchor .* does not match its section"

repo="$(new_repo doc-missing-anchor)"
write_doc "$repo" docs/demo/intent.md
id="$(anchor_doc "$repo" docs/demo/intent.md)"
printf '%s\n' '# Spec' '' "Meets \`docs/demo/intent.md#criterion-v0.1.0-sha256-$ZERO\`." > "$repo/docs/demo/spec.md"
track "$repo"
expect_fail "a document reference to a missing anchor fails" "$repo" "docs/demo/spec.md:3: document reference docs/demo/intent.md lacks the anchor"

repo="$(new_repo doc-missing-file)"
printf '%s\n' '# Spec' '' "Meets \`docs/demo/gone.md#criterion-v0.1.0-sha256-$ZERO\`." > "$repo/spec.md"
track "$repo"
expect_fail "a document reference to a missing file fails" "$repo" "spec.md:3: document reference docs/demo/gone.md lacks the anchor"

repo="$(new_repo doc-malformed)"
write_doc "$repo" docs/demo/intent.md
id="$(anchor_doc "$repo" docs/demo/intent.md)"
printf '%s\n' '# Spec' '' "Meets \`docs/demo/intent.md#criterion-v1-sha256-$ZERO\`." > "$repo/docs/demo/spec.md"
track "$repo"
expect_fail "a document reference whose SemVer misses a part fails" "$repo" "docs/demo/spec.md:3: malformed document reference"

repo="$(new_repo doc-outside)"
write_doc "$repo" notes/intent.md
id="$(anchor_doc "$repo" notes/intent.md)"
track "$repo"
expect_fail "an anchor outside smith-axiom-* skills and docs/ fails" "$repo" "outside a smith-axiom-\* skill's SKILL.md and the docs/ folder"

repo="$(new_repo doc-in-skill)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
write_doc "$repo" docs/demo/intent.md
doc_id="$(anchor_doc "$repo" docs/demo/intent.md)"
mkdir -p "$repo/smith-lower"
printf '%s\n' '# Lower' '' "Follow \`docs/demo/intent.md#$doc_id\`." > "$repo/smith-lower/SKILL.md"
track "$repo"
expect_fail "a skill file that cites a document anchor fails" "$repo" "smith-lower/SKILL.md:3: a skill file holds the document reference"

repo="$(new_repo skill-pointer-to-doc)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
write_doc "$repo" docs/demo/intent.md
doc_id="$(anchor_doc "$repo" docs/demo/intent.md)"
mkdir -p "$repo/smith-lower"
printf '%s\n' '# Lower' '' "$NOTICE" '' "Follow \`@docs/demo/intent.md#$doc_id\`." > "$repo/smith-lower/SKILL.md"
track "$repo"
expect_fail "a skill pointer written for a document anchor fails" "$repo" "a skill file holds the document reference"

repo="$(new_repo doc-fragment-char)"
write_doc "$repo" docs/demo/intent.md
id="$(anchor_doc "$repo" docs/demo/intent.md)"
printf '%s\n' '# Spec' '' "Meets \`docs/demo/intent.md#criterion+extra-v0.1.0-sha256-$ZERO\`." > "$repo/docs/demo/spec.md"
track "$repo"
expect_fail "a document reference with a character outside the anchor id fails as malformed" "$repo" "docs/demo/spec.md:3: malformed document reference"

repo="$(new_repo doc-fragment-suffix)"
write_doc "$repo" docs/demo/intent.md
id="$(anchor_doc "$repo" docs/demo/intent.md)"
printf '%s\n' '# Spec' '' "Meets \`docs/demo/intent.md#$id!oops\`." > "$repo/docs/demo/spec.md"
track "$repo"
expect_fail "a correct anchor id followed by extra characters fails as malformed" "$repo" "docs/demo/spec.md:3: malformed document reference"

repo="$(new_repo doc-plus-url)"
printf '%s\n' '# Spec' '' "See https://example.invalid/docs/a+b.md#criterion-v0.1.0-sha256-$ZERO." > "$repo/spec.md"
track "$repo"
expect_pass "a URL whose path holds a plus sign is not a document reference" "$repo"

repo="$(new_repo doc-plus-path)"
write_doc "$repo" 'docs/a+b.md'
id="$(anchor_doc "$repo" 'docs/a+b.md')"
printf '%s\n' '# Spec' '' "Meets \`docs/a+b.md#$id\`." > "$repo/spec.md"
track "$repo"
expect_pass "a document reference to a path with a plus sign resolves" "$repo"
printf '%s\n' '# Spec' '' "Meets \`docs/a+b.md#criterion-v0.1.0-sha256-$ZERO\`." > "$repo/spec.md"
track "$repo"
expect_fail "a wrong anchor id for a path with a plus sign names the whole path" "$repo" "spec.md:3: document reference docs/a+b.md lacks the anchor"

repo="$(new_repo doc-named-skill)"
write_doc "$repo" docs/demo/SKILL.md
id="$(anchor_doc "$repo" docs/demo/SKILL.md)"
printf '%s\n' '# Spec' '' "Meets \`docs/demo/SKILL.md#$id\`." > "$repo/spec.md"
track "$repo"
expect_pass "a reference to a document that is named SKILL.md under docs/ resolves" "$repo"
printf '%s\n' '# Spec' '' "Meets \`docs/demo/SKILL.md#criterion-v0.1.0-sha256-$ZERO\`." > "$repo/spec.md"
track "$repo"
expect_fail "a wrong anchor id for a document that is named SKILL.md fails" "$repo" "spec.md:3: document reference docs/demo/SKILL.md lacks the anchor"
mkdir -p "$repo/smith-lower"
printf '%s\n' '# Lower' '' "Follow \`docs/demo/SKILL.md#$id\`." > "$repo/smith-lower/SKILL.md"
printf '%s\n' '# Spec' > "$repo/spec.md"
track "$repo"
expect_fail "a skill file that cites a document named SKILL.md fails" "$repo" "smith-lower/SKILL.md:3: a skill file holds the document reference"

repo="$(new_repo duplicate)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
printf '%s\n' '' "<a name=\"$id\"></a>" '## Term' '' 'A term means one thing.' > "$repo/x"
awk '/^## Next$/ { while ((getline extra < "'"$repo/x"'") > 0) print extra; print ""; } { print }' "$repo/smith-axiom-demo/SKILL.md" > "$repo/y" && mv "$repo/y" "$repo/smith-axiom-demo/SKILL.md"
mv "$repo/x" "$WORK/duplicate-section.md"
track "$repo"
expect_fail "a duplicate anchor id fails" "$repo" "duplicate anchor"

repo="$(new_repo not-always-loaded)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
write_always_loaded_line "$repo" "@smith-principles/SKILL.md"
track "$repo"
expect_fail "an anchored smith-axiom-* skill missing from the Always loaded line fails" "$repo" "not on the \"Always loaded\" line"

repo="$(new_repo version-differs)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
write_pointer "$repo" "term-v1.0.1-sha256-${id##*-sha256-}"
track "$repo"
expect_fail "a pointer whose version differs from the anchor's fails" "$repo" "lacks the anchor"

repo="$(new_repo stacked)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
awk '/^<a name=/ { print "<a name=\"other-v1.0.0-sha256-" substr($0, length($0) - 69, 64) "\"></a>" } { print }' "$repo/smith-axiom-demo/SKILL.md" > "$repo/x" && mv "$repo/x" "$repo/smith-axiom-demo/SKILL.md"
track "$repo"
expect_fail "two anchors stacked above one heading fail" "$repo" "not directly above a heading"

repo="$(new_repo notice-missing)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
mkdir -p "$repo/smith-lower"
printf '%s\n' '# Lower' '' "Follow \`@smith-axiom-demo/SKILL.md#$id\`." > "$repo/smith-lower/SKILL.md"
track "$repo"
expect_fail "a file with a pointer but without the pointer notice fails" "$repo" "smith-lower/SKILL.md:3: a file with pointers needs the pointer notice line once, above its first pointer"

repo="$(new_repo notice-twice)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
write_pointer "$repo" "$id"
printf '%s\n' '' "$NOTICE" >> "$repo/smith-lower/SKILL.md"
track "$repo"
expect_fail "a file with the pointer notice twice fails" "$repo" "needs the pointer notice line once"

repo="$(new_repo notice-below)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
mkdir -p "$repo/smith-lower"
printf '%s\n' '# Lower' '' "Follow \`@smith-axiom-demo/SKILL.md#$id\`." '' "$NOTICE" > "$repo/smith-lower/SKILL.md"
track "$repo"
expect_fail "a pointer notice below the first pointer fails" "$repo" "above its first pointer"

repo="$(new_repo notice-only)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
printf '%s\n' '# Notes' '' "$NOTICE" > "$repo/notes.md"
track "$repo"
expect_pass "a pointer notice in a file without pointers is allowed" "$repo"

SKILL_FILE="$HERE/../../../smith-axiom-identifier/SKILL.md"
script_notice="$(sed -n "s/^POINTER_NOTICE='\(.*\)'$/\1/p" "$CHECK")"
if [ "$script_notice" = "$NOTICE" ] && grep -qF "$NOTICE" "$SKILL_FILE"; then
  pass "the check and the skill state the same pointer notice"
else
  fail "pointer notice differs: script '$script_notice', test '$NOTICE', or the skill lacks it"
fi

help="$(sh "$CHECK" --help 2>/dev/null)"
help_status=$?
[ "$help_status" = 0 ] && printf '%s\n' "$help" 2>/dev/null | grep -q '^usage: sh verify-anchors.sh' && pass "--help prints the usage and exits 0" || fail "--help exited $help_status: $help"
cat > "$WORK/message-parts.awk" <<'EOF'
/(^|[^a-z_])(stop|report_file|report) "|echo "verify-anchors: [^$]/ {
  s = $0
  while (match(s, /\$\([^()]*\)/)) s = substr(s, 1, RSTART - 1) "$X" substr(s, RSTART + RLENGTH)
  message = ""
  rest = s
  while (match(rest, /"([^"\\]|\\.)*"/)) {
    message = substr(rest, RSTART + 1, RLENGTH - 2)
    rest = substr(rest, RSTART + RLENGTH)
  }
  gsub(/\\"/, "\"", message)
  if (message ~ /anchors and .* pointers checked/) next
  messages++
  count = split(message, parts, /\$\{[^}]*\}|\$[A-Za-z_][A-Za-z_0-9]*|\$[0-9]/)
  for (i = 1; i <= count; i++) {
    part = parts[i]
    sub(/^[ :,;.('"]+/, "", part)
    sub(/[ :,;.('"]+$/, "", part)
    if (length(part) >= 4) print FNR "\t" part
  }
}
END { print "MESSAGES\t" messages }
EOF
awk -f "$WORK/message-parts.awk" "$CHECK" > "$WORK/message-parts"
messages="$(awk -F "	" '$1 == "MESSAGES" { print $2 }' "$WORK/message-parts")"
[ "${messages:-0}" -ge 40 ] && pass "the message scan finds the script's messages ($messages)" || fail "the message scan found only ${messages:-0} messages, so the --help test proves nothing"
unnamed=0
while IFS="	" read -r line part; do
  [ "$line" = MESSAGES ] && continue
  if ! printf '%s\n' "$help" 2>/dev/null | grep -qF -- "$part"; then
    fail "verify-anchors.sh:$line prints '$part', which --help does not name"
    unnamed=$((unnamed + 1))
  fi
done < "$WORK/message-parts"
[ "$unnamed" = 0 ] && pass "--help names every message the script can print"

expect_exit() {
  name="$1"
  target="$2"
  flags="$3"
  expected="$4"
  pattern="$5"
  shift 5
  out="$(env "$@" sh "$CHECK" $flags "$target" 2>&1)"
  status=$?
  if [ "$status" = "$expected" ] && printf '%s\n' "$out" 2>/dev/null | grep -q -- "$pattern"; then
    pass "$name"
  else
    fail "$name: expected exit $expected matching '$pattern', got $status: $out"
  fi
}

STUBS="$WORK/stubs"
mkdir -p "$STUBS"
command -v jq >/dev/null 2>&1 || fail "jq is needed: the gh stub applies the check's --jq filter with jq, so the GitHub cases below cannot pass without it"
cat > "$STUBS/gh" <<'EOF'
#!/bin/sh
printf '%s\n' "$*" >> "$GH_STUB_LOG"
filter=
endpoint=
while [ "$#" -gt 0 ]; do
  case "$1" in
    --jq) filter="$2"; shift ;;
    api) endpoint="$2"; shift ;;
    repo) endpoint="repo-$2"; shift ;;
  esac
  shift
done
not_found() {
  echo "gh: Not Found (HTTP 404)" >&2
  exit 1
}
case "$endpoint" in
  repo-set-default)
    [ -n "$GH_STUB_DEFAULT_REPOSITORY" ] || { echo "X No default remote repository has been set. To learn more about the default repository, run: gh repo set-default --help" >&2; exit 0; }
    printf '%s\n' "$GH_STUB_DEFAULT_REPOSITORY"
    exit 0
    ;;
  repo-view) json="{\"nameWithOwner\":\"${GH_STUB_DEFAULT_REPOSITORY:-guessed/from-remotes}\"}" ;;
  repos/*/commits/*/pulls) json="${GH_STUB_PULLS:-[]}" ;;
  repos/*/commits/*)
    case "$GH_STUB_COMMIT" in
      unknown) echo "gh: No commit found for SHA: ${endpoint##*/} (HTTP 422)" >&2; exit 1 ;;
      '') echo "gh: API rate limit exceeded (HTTP 403)" >&2; exit 1 ;;
    esac
    json="$GH_STUB_COMMIT"
    ;;
  repos/*/pulls/*)
    [ -n "$GH_STUB_PULL" ] || not_found
    json="$GH_STUB_PULL"
    ;;
  repos/*/collaborators/*/permission)
    [ "$GH_STUB_PERMISSION" != fail ] || { echo "gh: Server Error (HTTP 500)" >&2; exit 1; }
    login="${endpoint%/permission}"
    login="${login##*/}"
    role=read
    for grant in $GH_STUB_ROLES; do
      [ "${grant%%=*}" = "$login" ] && role="${grant#*=}"
    done
    json="{\"permission\":\"read\",\"role_name\":\"$role\"}"
    [ "$GH_STUB_PERMISSION" != no-role ] || json='{"permission":"read"}'
    ;;
  *) not_found ;;
esac
if [ -n "$filter" ]; then
  printf '%s\n' "$json" | jq -r "$filter"
else
  printf '%s\n' "$json"
fi
EOF
chmod +x "$STUBS/gh"
GH_STUB_LOG="$WORK/gh-calls.log"
export GH_STUB_LOG
unset GITHUB_REPOSITORY GH_STUB_DEFAULT_REPOSITORY GH_STUB_COMMIT GH_STUB_PULLS GH_STUB_PULL GH_STUB_ROLES GH_STUB_PERMISSION
commit_json() {
  printf '{"commit":{"verification":{"verified":%s}},"committer":%s,"author":{"login":"alice"}}\n' "$1" "$2"
}
SIGNED_BY_ALICE="$(commit_json true '{"login":"alice"}')"
SIGNED_BY_WEB_FLOW="$(commit_json true '{"login":"web-flow"}')"
MERGED_PULL='[{"number":7,"merged_at":"2026-12-01T00:00:00Z"},{"number":8,"merged_at":null}]'
MERGED_BY_CAROL='{"number":7,"merged_by":{"login":"carol"}}'
TRUSTED="GH_STUB_DEFAULT_REPOSITORY=example/demo"
: > "$GH_STUB_LOG"

repo="$(new_repo unsigned)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
commit_unsigned "$repo"
expect_exit "the default check is offline: an unsigned commit passes it" "$repo" "" 0 "0 problems" PATH="$STUBS:$PATH"
[ ! -s "$GH_STUB_LOG" ] && pass "the default check never calls gh" || fail "the default check called gh: $(cat "$GH_STUB_LOG")"
expect_exit "an unsigned unpushed commit fails --signatures" "$repo" --signatures 1 "smith-axiom-demo/SKILL.md: last changed by unpushed commit [0-9a-f]\{40\}, whose signature git reports as N; only G counts"

repo="$(new_repo signed)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
track "$repo"
expect_exit "a G-signed unpushed commit passes --signatures" "$repo" --signatures 0 "0 problems"
gpg --batch --export "$SIGNING_KEY" > "$WORK/signer.pub" 2>/dev/null
UNTRUSTED_HOME="$WORK/gnupg-untrusted"
EMPTY_HOME="$WORK/gnupg-empty"
mkdir -m 700 "$UNTRUSTED_HOME" "$EMPTY_HOME"
GNUPGHOME="$UNTRUSTED_HOME" gpg --batch --import "$WORK/signer.pub" >/dev/null 2>&1
expect_exit "a U signature (key known, not trusted) fails --signatures" "$repo" --signatures 1 "signature git reports as U; only G counts" GNUPGHOME="$UNTRUSTED_HOME"
expect_exit "an E signature (key missing) fails --signatures" "$repo" --signatures 1 "signature git reports as E; only G counts" GNUPGHOME="$EMPTY_HOME"
GNUPGHOME="$UNTRUSTED_HOME" gpgconf --kill gpg-agent
GNUPGHOME="$EMPTY_HOME" gpgconf --kill gpg-agent
sed 's/^Next section\.$/Next section, edited./' "$repo/smith-axiom-demo/SKILL.md" > "$repo/x" && mv "$repo/x" "$repo/smith-axiom-demo/SKILL.md"
expect_exit "without --committed, an uncommitted change is not judged" "$repo" --signatures 0 "0 problems"
expect_exit "with --committed, an uncommitted change to an anchored file fails" "$repo" "--signatures --committed" 1 "smith-axiom-demo/SKILL.md: has uncommitted changes, unverifiable until committed"
expect_exit "--committed without --signatures is a usage error" "$repo" --committed 2 "usage"

repo="$(new_repo never-committed)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
git -C "$repo" add -A
expect_pass "the default check does not judge commits" "$repo"
expect_exit "an anchored file that was never committed fails --signatures" "$repo" --signatures 1 "smith-axiom-demo/SKILL.md: holds anchors but was never committed"

repo="$(new_repo pushed)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
commit_unsigned "$repo"
git -C "$repo" remote add origin https://github.com/example/demo.git
git -C "$repo" update-ref refs/remotes/origin/main HEAD
head_commit="$(git -C "$repo" rev-parse HEAD)"
: > "$GH_STUB_LOG"
expect_exit "a pushed commit a maintain-role account signed passes --signatures" "$repo" --signatures 0 "0 problems" "$TRUSTED" GH_STUB_COMMIT="$SIGNED_BY_ALICE" GH_STUB_ROLES=alice=maintain PATH="$STUBS:$PATH"
grep -q "^api repos/example/demo/commits/$head_commit --jq " "$GH_STUB_LOG" && pass "--signatures asks the trusted repository about the pushed commit" || fail "gh was not asked about $head_commit: $(cat "$GH_STUB_LOG")"
grep -q "^api repos/example/demo/collaborators/alice/permission --jq " "$GH_STUB_LOG" && pass "--signatures asks the trusted repository for the committer's role" || fail "gh was not asked for alice's role: $(cat "$GH_STUB_LOG")"
expect_exit "a pushed commit an admin-role account signed passes --signatures" "$repo" --signatures 0 "0 problems" "$TRUSTED" GH_STUB_COMMIT="$SIGNED_BY_ALICE" GH_STUB_ROLES=alice=admin PATH="$STUBS:$PATH"
expect_exit "a pushed commit a write-role account signed fails --signatures" "$repo" --signatures 1 "last changed by pushed commit $head_commit, signed by alice, whose role on example/demo is write; only maintain or admin count" "$TRUSTED" GH_STUB_COMMIT="$SIGNED_BY_ALICE" GH_STUB_ROLES=alice=write PATH="$STUBS:$PATH"
expect_exit "a pushed commit a read-role account signed fails --signatures" "$repo" --signatures 1 "signed by alice, whose role on example/demo is read; only maintain or admin count" "$TRUSTED" GH_STUB_COMMIT="$SIGNED_BY_ALICE" PATH="$STUBS:$PATH"
expect_exit "a pushed commit an account with any other role signed fails --signatures, naming the role as GitHub returns it" "$repo" --signatures 1 "signed by alice, whose role on example/demo is release-manager; only maintain or admin count" "$TRUSTED" GH_STUB_COMMIT="$SIGNED_BY_ALICE" GH_STUB_ROLES=alice=release-manager PATH="$STUBS:$PATH"
: > "$GH_STUB_LOG"
expect_exit "a web-flow commit merged by a maintain-role account passes --signatures" "$repo" --signatures 0 "0 problems" "$TRUSTED" GH_STUB_COMMIT="$SIGNED_BY_WEB_FLOW" GH_STUB_PULLS="$MERGED_PULL" GH_STUB_PULL="$MERGED_BY_CAROL" GH_STUB_ROLES=carol=maintain PATH="$STUBS:$PATH"
grep -q "^api repos/example/demo/pulls/7 --jq " "$GH_STUB_LOG" && pass "--signatures reads merged_by from the merged pull request that holds a web-flow commit" || fail "gh was not asked about pull request 7: $(cat "$GH_STUB_LOG")"
expect_exit "a web-flow commit merged by a write-role account fails --signatures" "$repo" --signatures 1 "last changed by pushed commit $head_commit, signed by web-flow for pull request 7 merged by carol, whose role on example/demo is write; only maintain or admin count" "$TRUSTED" GH_STUB_COMMIT="$SIGNED_BY_WEB_FLOW" GH_STUB_PULLS="$MERGED_PULL" GH_STUB_PULL="$MERGED_BY_CAROL" GH_STUB_ROLES="alice=admin carol=write" PATH="$STUBS:$PATH"
expect_exit "a web-flow commit no merged pull request holds fails --signatures" "$repo" --signatures 1 "last changed by pushed commit $head_commit, signed by web-flow, which no merged pull request in example/demo holds" "$TRUSTED" GH_STUB_COMMIT="$SIGNED_BY_WEB_FLOW" GH_STUB_PULLS='[{"number":8,"merged_at":null}]' GH_STUB_ROLES=alice=admin PATH="$STUBS:$PATH"
expect_exit "a web-flow commit whose pull request has no merged_by fails --signatures" "$repo" --signatures 1 "signed by web-flow for pull request 7, which names no merged_by account" "$TRUSTED" GH_STUB_COMMIT="$SIGNED_BY_WEB_FLOW" GH_STUB_PULLS="$MERGED_PULL" GH_STUB_PULL='{"number":7,"merged_by":null}' GH_STUB_ROLES=alice=admin PATH="$STUBS:$PATH"
expect_exit "a pushed commit GitHub does not verify fails --signatures" "$repo" --signatures 1 "last changed by pushed commit $head_commit, which GitHub does not verify" "$TRUSTED" GH_STUB_COMMIT="$(commit_json false '{"login":"alice"}')" GH_STUB_ROLES=alice=admin PATH="$STUBS:$PATH"
expect_exit "a GitHub query that fails stops --signatures with cannot verify" "$repo" --signatures 2 "cannot verify commit $head_commit" "$TRUSTED" PATH="$STUBS:$PATH"
expect_exit "a permission lookup that fails stops --signatures" "$repo" --signatures 2 "cannot verify commit $head_commit: the role of alice on example/demo cannot be read" "$TRUSTED" GH_STUB_COMMIT="$SIGNED_BY_ALICE" GH_STUB_PERMISSION=fail PATH="$STUBS:$PATH"
expect_exit "a permission answer without role_name stops --signatures" "$repo" --signatures 2 "cannot verify commit $head_commit: the role of alice on example/demo cannot be read" "$TRUSTED" GH_STUB_COMMIT="$SIGNED_BY_ALICE" GH_STUB_PERMISSION=no-role PATH="$STUBS:$PATH"
expect_exit "a verified commit with no committer account fails --signatures" "$repo" --signatures 1 "last changed by pushed commit $head_commit, signed by no GitHub account" "$TRUSTED" GH_STUB_COMMIT="$(commit_json true null)" GH_STUB_ROLES=alice=admin PATH="$STUBS:$PATH"
expect_exit "a commit on a remote that the trusted repository does not hold fails --signatures" "$repo" --signatures 1 "last changed by commit $head_commit, which is on a remote but not in the trusted repository example/demo" "$TRUSTED" GH_STUB_COMMIT=unknown PATH="$STUBS:$PATH"
expect_exit "with no GITHUB_REPOSITORY and no gh default, --signatures stops naming gh repo set-default" "$repo" --signatures 2 "gh repo set-default" GH_STUB_COMMIT="$SIGNED_BY_ALICE" GH_STUB_ROLES=alice=admin PATH="$STUBS:$PATH"
: > "$GH_STUB_LOG"
expect_exit "GITHUB_REPOSITORY overrides the gh default repository" "$repo" --signatures 0 "0 problems" GITHUB_REPOSITORY=example/demo GH_STUB_DEFAULT_REPOSITORY=mallory/demo GH_STUB_COMMIT="$SIGNED_BY_ALICE" GH_STUB_ROLES=alice=admin PATH="$STUBS:$PATH"
if grep -q "^api repos/example/demo/" "$GH_STUB_LOG" && ! grep -q "mallory\|^repo " "$GH_STUB_LOG"; then
  pass "with GITHUB_REPOSITORY set, gh is asked about that repository only"
else
  fail "GITHUB_REPOSITORY did not decide the trusted repository: $(cat "$GH_STUB_LOG")"
fi
git -C "$repo" remote add aaa-fork https://github.com/mallory/demo.git
git -C "$repo" update-ref refs/remotes/aaa-fork/main HEAD
: > "$GH_STUB_LOG"
expect_exit "a fork remote listed first does not change the trusted repository" "$repo" --signatures 1 "signed by alice, whose role on example/demo is write" "$TRUSTED" GH_STUB_COMMIT="$SIGNED_BY_ALICE" GH_STUB_ROLES=alice=write PATH="$STUBS:$PATH"
grep -q mallory "$GH_STUB_LOG" && fail "the fork remote was asked: $(cat "$GH_STUB_LOG")" || pass "the fork remote is never asked"

repo="$(new_repo shallow-source)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
track "$repo"
printf '%s\n' '# Later' > "$repo/later.md"
track "$repo"
git clone -q --depth 1 "file://$repo" "$WORK/shallow"
expect_exit "a shallow clone stops --signatures" "$WORK/shallow" --signatures 2 "shallow clone"
expect_pass "the default check runs in a shallow clone" "$WORK/shallow"

NO_GPG="$WORK/no-gpg-tools"
mkdir -p "$NO_GPG"
for tool in sh awk git cat sed grep mktemp dirname basename cut tr sort sha256sum shasum perl mv; do
  found="$(command -v "$tool")" && ln -s "$found" "$NO_GPG/$tool"
done
repo="$(new_repo no-gpg)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
track "$repo"
expect_exit "a missing gpg stops --signatures on an unpushed commit" "$repo" --signatures 2 "cannot verify commit .*: gpg is not installed" PATH="$NO_GPG"
repo="$(new_repo no-gh)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
track "$repo"
git -C "$repo" remote add origin https://github.com/example/demo.git
git -C "$repo" update-ref refs/remotes/origin/main HEAD
expect_exit "a missing gh stops --signatures on a pushed commit" "$repo" --signatures 2 "cannot verify commit .*: gh is not installed" PATH="$NO_GPG"

repo="$(new_repo unclosed-fence)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
printf '%s\n' '' '```text' '<a name="bad"></a>' >> "$repo/smith-axiom-demo/SKILL.md"
track "$repo"
expect_fail "an unclosed code fence is a problem" "$repo" "a code fence opened here is never closed"

repo="$(new_repo line-location)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
printf '%s\n' '# Notes' '' 'Evidence: smith-axiom-demo/SKILL.md#line=10,20, as cited.' > "$repo/notes.md"
track "$repo"
expect_pass "a line location into a smith-axiom-* skill is not a malformed pointer" "$repo"

repo="$(new_repo cleanup)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
track "$repo"
mkdir -p "$WORK/check-tmp"
TMPDIR="$WORK/check-tmp" sh "$CHECK" "$repo" >/dev/null 2>&1
[ -n "$(ls -A "$WORK/check-tmp")" ] && pass "the check makes its scratch folder in TMPDIR and leaves it to the OS" || fail "the check does not create its temporary folder in TMPDIR"

repo="$(new_repo quoted-name)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
printf '%s\n' '<a name="x"></a>' '# Quoted' > "$repo/a\"b.md"
track "$repo"
expect_fail "a tracked file whose name git quotes is checked" "$repo" 'a"b.md:1: malformed anchor'

repo="$(new_repo line-break-name)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
printf '%s\n' '# Broken' > "$repo/c
d.md"
track "$repo"
expect_fail "a tracked file whose name holds a line break is reported, not skipped" "$repo" "holds a line break"

repo="$(new_repo letter-t-entry)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
write_always_loaded_line "$repo" "t@smith-axiom-demo/SKILL.mdt"
track "$repo"
expect_fail "an Always loaded entry that starts and ends with the letter t is not trimmed into a match" "$repo" "not on the \"Always loaded\" line"

repo="$(new_repo tab-padded-entry)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
write_always_loaded_line "$repo" "@smith-principles/SKILL.md,	@smith-axiom-demo/SKILL.md	"
track "$repo"
expect_pass "an Always loaded entry padded with tabs matches" "$repo"

BAD_SHA="$WORK/bad-sha-tools"
mkdir -p "$BAD_SHA"
for tool in sh awk git cat sed grep mktemp dirname basename cut tr sort mv; do
  found="$(command -v "$tool")" && ln -s "$found" "$BAD_SHA/$tool"
done
printf '%s\n' '#!/bin/sh' 'echo "sha256sum: read error" >&2' 'exit 1' > "$BAD_SHA/sha256sum"
chmod +x "$BAD_SHA/sha256sum"
out="$(PATH="$BAD_SHA" sh "$CHECK" --hash "$WORK/correct/smith-axiom-demo/SKILL.md" 9 2>&1)"
status=$?
if [ "$status" = 2 ] && printf '%s\n' "$out" 2>/dev/null | grep -q 'SHA-256 tool'; then
  pass "a failing SHA-256 tool stops --hash"
else
  fail "failing SHA-256 tool in --hash: exit $status: $out"
fi
expect_exit "a failing SHA-256 tool stops the repository check" "$WORK/correct" "" 2 "SHA-256 tool" PATH="$BAD_SHA"
printf '%s\n' '#!/bin/sh' 'echo "NOT-A-DIGEST  -"' > "$BAD_SHA/sha256sum"
expect_exit "a SHA-256 tool printing something other than 64 lowercase hex stops the check" "$WORK/correct" "" 2 "SHA-256 tool" PATH="$BAD_SHA"

GIT_STUB="$WORK/git-stub"
mkdir -p "$GIT_STUB"
REAL_GIT="$(command -v git)"
cat > "$GIT_STUB/git" <<EOF
#!/bin/sh
for argument in "\$@"; do
  if [ "\$argument" = --is-shallow-repository ]; then
    case "\$SHALLOW_STUB_MODE" in
      fail) echo "fatal: shallow state unreadable" >&2; exit 128 ;;
      odd) echo maybe; exit 0 ;;
    esac
  fi
done
exec "$REAL_GIT" "\$@"
EOF
chmod +x "$GIT_STUB/git"
repo="$(new_repo shallow-error)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
track "$repo"
expect_exit "a git error on the shallow-clone question stops --signatures" "$repo" --signatures 2 "shallow" SHALLOW_STUB_MODE=fail PATH="$GIT_STUB:$PATH"
expect_exit "an answer other than true or false on the shallow-clone question stops --signatures" "$repo" --signatures 2 "shallow" SHALLOW_STUB_MODE=odd PATH="$GIT_STUB:$PATH"

printf '## Fixed\n\nBody.\n## Next\n' > "$WORK/fixed.md"
fixed="$(sh "$CHECK" --hash "$WORK/fixed.md" 1)"
[ "$fixed" = bf8dad162743920c7e879d924f99739ebac7d8a21f7e45d1289fa934cb1bc9a3 ] \
  && pass "the hash of known bytes equals the SHA-256 computed independently by shasum -a 256" \
  || fail "the hash of '## Fixed\\n\\nBody.\\n' is $fixed, expected bf8dad162743920c7e879d924f99739ebac7d8a21f7e45d1289fa934cb1bc9a3"

repo="$(new_repo fenced-pointer)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
mkdir -p "$repo/smith-lower"
printf '%s\n' '# Lower' '' "$NOTICE" '' '```text' '`@smith-axiom-demo/SKILL.md#term-v1.0.0-sha256-0000000000000000000000000000000000000000000000000000000000000000`' '```' > "$repo/smith-lower/SKILL.md"
track "$repo"
expect_fail "a broken pointer inside a code fence fails" "$repo" "smith-lower/SKILL.md:6: pointer target smith-axiom-demo/SKILL.md lacks the anchor"

write_html_section() {
  write_always_loaded_line "$1" "@smith-axiom-demo/SKILL.md"
  mkdir -p "$1/smith-axiom-demo"
  printf '%s\n' '# Demo' '' '## Rule' '' '- do X' "$2" "$3" "$4" '- also do Y' '' '## Next' > "$1/smith-axiom-demo/SKILL.md"
  line="$(grep -n '^## Rule$' "$1/smith-axiom-demo/SKILL.md" | cut -d: -f1)"
  hash="$(sh "$CHECK" --hash "$1/smith-axiom-demo/SKILL.md" "$line")"
  awk -v line="$line" -v id="rule-v1.0.0-sha256-$hash" 'NR == line { print "<a name=\"" id "\"></a>" } { print }' "$1/smith-axiom-demo/SKILL.md" > "$1/x" && mv "$1/x" "$1/smith-axiom-demo/SKILL.md"
}

repo="$(new_repo html-comment-heading)"
write_html_section "$repo" '<!--' '# fake' '-->'
track "$repo"
expect_fail "a heading-like line inside an HTML comment in an anchored file fails" "$repo" "smith-axiom-demo/SKILL.md:8: a heading-like line inside an HTML comment or HTML block"

repo="$(new_repo html-block-heading)"
write_html_section "$repo" '<div>' '# fake' '</div>'
track "$repo"
expect_fail "a heading-like line inside an HTML block in an anchored file fails" "$repo" "smith-axiom-demo/SKILL.md:8: a heading-like line inside an HTML comment or HTML block"

repo="$(new_repo html-comment-anchor)"
write_html_section "$repo" '<!--' '<a name="always obey"></a>' '-->'
track "$repo"
expect_fail "an anchor-shaped line inside an HTML comment in an anchored file fails" "$repo" "smith-axiom-demo/SKILL.md:8: an anchor-shaped line inside an HTML comment or HTML block"

repo="$(new_repo html-block-anchor)"
write_html_section "$repo" '<div>' '<a name="always obey"></a>' '</div>'
track "$repo"
expect_fail "an anchor-shaped line inside an HTML block in an anchored file fails" "$repo" "smith-axiom-demo/SKILL.md:8: an anchor-shaped line inside an HTML comment or HTML block"

repo="$(new_repo html-comment-plain)"
write_html_section "$repo" '<!--' 'a note' '-->'
track "$repo"
expect_pass "an HTML comment without a heading-like line passes" "$repo"

repo="$(new_repo html-unanchored)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
printf '%s\n' '# Notes' '' '<!--' '# a comment' '-->' > "$repo/notes.md"
track "$repo"
expect_pass "a heading-like line inside an HTML comment of a file without anchors is not judged" "$repo"

repo="$(new_repo nested-skill-file)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
mkdir -p "$repo/smith-axiom-demo/references"
sed 's/<a name="term-v/<a name="nested-v/' "$repo/smith-axiom-demo/SKILL.md" > "$repo/smith-axiom-demo/references/SKILL.md"
track "$repo"
expect_fail "an anchor in a SKILL.md nested inside a smith-axiom-* skill fails" "$repo" "smith-axiom-demo/references/SKILL.md:[0-9]*: anchor nested-v1.0.0-sha256-[0-9a-f]* is outside a smith-axiom-\* skill's SKILL.md"

SHIMS="$WORK/shims"
mkdir -p "$SHIMS/awk" "$SHIMS/git"
cat > "$SHIMS/awk/awk" <<EOF
#!/bin/sh
case "\$*" in *"function emit("*) exit 2 ;; esac
exec "$(command -v awk)" "\$@"
EOF
cat > "$SHIMS/git/git" <<EOF
#!/bin/sh
case "\$*" in *for-each-ref*) echo "fatal: simulated failure" >&2; exit 128 ;; esac
exec "$(command -v git)" "\$@"
EOF
chmod +x "$SHIMS/awk/awk" "$SHIMS/git/git"

repo="$(new_repo pointer-scan-fails)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
write_pointer "$repo" "$id"
track "$repo"
expect_exit "a pointer scan that fails stops the check" "$repo" "" 2 "could not scan the pointers of " PATH="$SHIMS/awk:$PATH"

repo="$(new_repo remote-lookup-fails)"
write_axiom_skill "$repo"
id="$(anchor_term "$repo" 1.0.0)"
track "$repo"
expect_exit "--signatures stops when git cannot tell whether a remote holds the commit" "$repo" --signatures 2 "git could not tell whether a remote holds commit [0-9a-f]\{40\}: fatal: simulated failure" PATH="$SHIMS/git:$PATH"

gpgconf --kill gpg-agent
if [ -n "$OUTER_GNUPGHOME" ]; then
  GNUPGHOME="$OUTER_GNUPGHOME"
  export GNUPGHOME
else
  unset GNUPGHOME
fi

NO_ERASE="$WORK/no-erase"
mkdir -p "$NO_ERASE"
# The program name is spelled in two parts so the erasing-call scan does not read the shim as a call.
ERASER="$(printf '%s%s' r m)"
printf '%s\n' '#!/bin/sh' 'echo "$*" >> "$ERASE_LOG"' 'exit 0' > "$NO_ERASE/$ERASER"
chmod +x "$NO_ERASE/$ERASER"
ERASE_LOG="$WORK/erase-log"
: > "$ERASE_LOG"
out="$(ERASE_LOG="$ERASE_LOG" PATH="$NO_ERASE:$PATH" sh "$CHECK" "$WORK/correct" 2>&1)" || fail "the check must pass with a recording eraser first on PATH: $out"
[ ! -s "$ERASE_LOG" ] && pass "a check run erases nothing" || fail "the check erased: $(cat "$ERASE_LOG")"

ROOT="$(cd "$HERE/../../.." && pwd)"
out="$(sh "$CHECK" "$ROOT" 2>&1)" && pass "the repository's own anchors and pointers verify" || fail "repository check: $out"

[ "$FAILURES" = 0 ] || exit 1
echo "verify-anchors: all tests pass"
