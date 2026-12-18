# Spec: incomplete-heredocs core

> The why is in `intent.md`; the decision is in `adr/`. The code is
> `smith-git/scripts/lib/incomplete-heredocs.mjs`, over `hereDocumentsIn` of
> `smith-git/scripts/lib/shell-scan.mjs`. The test is
> `tests/smith-git/scripts/lib/incomplete-heredocs.sh`; the cases are
> `tools/test/fixtures/smith-git/scripts/lib/incomplete-heredocs/commands.tsv`.

## §empty

**EARS**: When a command holds a heredoc whose body, the lines between the
operator line and the terminator line, has no non-whitespace character, the
module shall return a verdict that names the empty heredoc and its delimiter.

**GWT**:
- Given `cat > f.md <<EOF`, a newline and `EOF`
- When `judgeHeredocs` runs
- Then it returns a finding of kind `empty` with delimiter `EOF`, and a reason
  that starts `heredoc-guard: this command has an empty heredoc (EOF)`.

## §unterminated

**EARS**: When a command holds a heredoc operator whose terminator line never
appears, the module shall return a verdict that names the unterminated heredoc
and its delimiter.

**GWT**:
- Given `cat <<EOF`, a newline and `body`
- When `judgeHeredocs` runs
- Then it returns a finding of kind `unterminated` with delimiter `EOF`.

## §delimiters

**EARS**: The module shall read the delimiter as the shell does: quoted with
`'` or `"`, escaped or bare. A terminator line equals the delimiter exactly;
with `<<-` leading tabs, and only tabs, are stripped first.

**GWT**:
- Given `cat <<-EOF`, a newline, a tab and `EOF`
- When `judgeHeredocs` runs
- Then it returns an `empty` finding; with a tab-indented line `text` before
  the terminator it returns `null`.
- Given `cat <<EOF`, a body line of two spaces and `EOF`, and then `EOF`
- When `judgeHeredocs` runs
- Then it returns `null`; with `EOF` followed by a space as the last line, or
  with `<<-` and a terminator indented by spaces, it returns an
  `unterminated` finding.

## §complete

**EARS**: While every heredoc of a command has a terminator line and a body
with text, the module shall return `null`.

**GWT**:
- Given `cat > f.md <<EOF`, a newline, `text`, a newline and `EOF`
- When `judgeHeredocs` runs
- Then it returns `null`.

## §not-a-heredoc

**EARS**: The module shall not treat a here-string `<<<`, a `<<` inside quotes
or a comment, or a shift inside arithmetic (`$((1<<2))`, `$(( x << y ))`,
`(( x << y ))`) as a heredoc.

**GWT**:
- Given `cat <<< hello`, `echo 'cat <<EOF'`, `ls # cat <<EOF` and
  `echo $(( x << y ))`
- When `judgeHeredocs` runs on each
- Then each returns `null`.

## §nested

**EARS**: The module shall judge a heredoc inside a command substitution, and
shall report one heredoc once.

**GWT**:
- Given `x=$(cat <<EOF`, a newline, `EOF`, a newline and `)`
- When `judgeHeredocs` runs
- Then it returns exactly one `empty` finding.

## §reason

**EARS**: The reason shall name the delimiter and the fix: for an empty
heredoc, write the body or write the file with the file tool; for an
unterminated one, add the terminator line after the body or write the file with
the file tool, and say that the rest of the command becomes its body.

**GWT**:
- Given the two commands above
- When `judgeHeredocs` runs
- Then the reasons equal the texts fixed in the test, word for word; the
  findings of one command are joined in one reason.

## §not-a-command

**EARS**: When the input is not a string, the module shall return `null`.

**GWT**:
- Given `undefined`, `null`, `42` and `{}`
- When `judgeHeredocs` runs on each
- Then each returns `null`.

## §shell

**EARS**: The reason for an unterminated heredoc shall rest on what bash does
when the command is one argument and stdin is closed.

**GWT**:
- Given `bash -c` with a heredoc without a terminator and stdin from
  `/dev/null`
- When it runs
- Then bash exits 0, warns that the here-document is delimited by end of file,
  and its output is the rest of the command; an empty heredoc gives an empty
  file and exit 0.
