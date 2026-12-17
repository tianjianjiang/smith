#!/bin/sh
HERE="$(cd "$(dirname "$0")" && pwd)"
MODULE="$HERE/../../../../smith-git/scripts/lib/git-command-tokenizer.mjs"

fail() { echo "FAIL: $1"; exit 1; }

assert_json() {
  got=$(node --input-type=module -e "
    import { $2 } from \"$MODULE\";
    console.log(JSON.stringify($2($3)));
  ")
  [ "$got" = "$4" ] || fail "$1 (expected $4, got $got)"
}

assert_json "single segment, no separators" commandSegments '"git status"' \
  '[["git","status"]]'
assert_json "semicolon-chained segments" commandSegments '"git status; git branch"' \
  '[["git","status"],["git","branch"]]'
assert_json "double-ampersand-chained segments" commandSegments '"git status && git branch"' \
  '[["git","status"],["git","branch"]]'
assert_json "the ampersand of 2>&1 does not split the segment" commandSegments '"git push 2>&1"' \
  '[["git","push","2>&1"]]'
assert_json "the ampersand of <&0 does not split the segment" commandSegments '"git push <&0"' \
  '[["git","push","<&0"]]'
assert_json "the ampersand of &> does not split the segment" commandSegments '"git push &> out.txt"' \
  '[["git","push","&>","out.txt"]]'
assert_json "a lone ampersand still splits the segment" commandSegments '"git status & git push"' \
  '[["git","status"],["git","push"]]'
assert_json "an escaped > before an ampersand still splits the segment" commandSegments '"echo \\>& git push"' \
  '[["echo",">"],["git","push"]]'
assert_json "a quoted > before an ampersand still splits the segment" commandSegments "\"echo '>'& git push\"" \
  '[["echo",">"],["git","push"]]'
assert_json "a separator character inside quotes does not split the segment" commandSegments \
  '"git commit -m \"fix; thing\""' \
  '[["git","commit","-m","fix; thing"]]'
assert_json "quotes are stripped from a whole token" commandSegments '"git checkout -b \"feat/x\""' \
  '[["git","checkout","-b","feat/x"]]'
assert_json "whitespace inside quotes stays in one token" commandSegments \
  '"git -C \"/repo with spaces\" branch x"' \
  '[["git","-C","/repo with spaces","branch","x"]]'
assert_json "leading env assignments are stripped" commandSegments '"FOO=bar BAZ=qux git status"' \
  '[["git","status"]]'
assert_json "empty segments from repeated separators are dropped" commandSegments '"git status ;; git branch"' \
  '[["git","status"],["git","branch"]]'
assert_json "a backslash-escaped space keeps a global option's value in one token" commandSegments \
  '"git -C /repo\\ with\\ spaces branch x"' \
  '[["git","-C","/repo with spaces","branch","x"]]'
assert_json "a backslash-escaped separator does not split the segment" commandSegments \
  '"git branch feat/valid\\;kept-literal"' \
  '[["git","branch","feat/valid;kept-literal"]]'
assert_json "a backslash-escaped newline joins a continued command with no gap" commandSegments \
  '"git checkout -b \\\nfeat/x"' \
  '[["git","checkout","-b","feat/x"]]'
assert_json "a backslash-escaped quote inside a quoted token does not end it early" commandSegments \
  '`git commit -m "fix \\"quoted\\" thing"`' \
  '[["git","commit","-m","fix \"quoted\" thing"]]'

assert_json "global -C option is skipped" gitSubcommandArguments '["git","-C","/repo","branch","x"]' \
  '{"subcommand":"branch","args":["x"]}'
assert_json "global -c key=value option is skipped" gitSubcommandArguments '["git","-c","user.name=x","branch","y"]' \
  '{"subcommand":"branch","args":["y"]}'
assert_json "global --config-env option is skipped" gitSubcommandArguments \
  '["git","--config-env","core.pager=X","branch","y"]' \
  '{"subcommand":"branch","args":["y"]}'
assert_json "non-git first token returns null" gitSubcommandArguments '["echo","git","branch"]' \
  'null'
assert_json "git with no subcommand returns null" gitSubcommandArguments '["git"]' \
  'null'

assert_json "unwrapped: plain command passes through" unwrappedCommandSegments '"git status"' \
  '[["git","status"]]'
assert_json "unwrapped: eval-wrapped command is unwrapped" unwrappedCommandSegments \
  '"eval \"git branch bad_name\""' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: sh -c wrapped command is unwrapped" unwrappedCommandSegments \
  '"sh -c \"git branch bad_name\""' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: bash -c wrapped command is unwrapped" unwrappedCommandSegments \
  '"bash -c \"git branch bad_name\""' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: bash -e -c (option flags before -c) is still unwrapped" unwrappedCommandSegments \
  '"bash -e -c \"git branch bad_name\""' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: bash -ec (clustered short flags ending in c) is still unwrapped" unwrappedCommandSegments \
  '"bash -ec \"git branch bad_name\""' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: sh -xc (clustered short flags ending in c) is still unwrapped" unwrappedCommandSegments \
  '"sh -xc \"git branch bad_name\""' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: bash -O extglob -c (value-taking shell option before -c) is still unwrapped" unwrappedCommandSegments \
  '"bash -O extglob -c \"git branch bad_name\""' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: bash -o pipefail -c (value-taking shell option before -c) is still unwrapped" unwrappedCommandSegments \
  '"bash -o pipefail -c \"git branch bad_name\""' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: command-prefixed invocation strips the prefix" unwrappedCommandSegments \
  '"command git branch bad_name"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: command -p (POSIX default-PATH flag) is also stripped" unwrappedCommandSegments \
  '"command -p git branch bad_name"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: absolute-path invocation is normalized to its basename" unwrappedCommandSegments \
  '"/usr/bin/git branch bad_name"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: sudo-prefixed invocation strips the prefix" unwrappedCommandSegments \
  '"sudo git branch bad_name"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: sudo with a boolean flag before the target still strips the prefix" unwrappedCommandSegments \
  '"sudo -n git branch bad_name"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: nohup-prefixed invocation strips the prefix" unwrappedCommandSegments \
  '"nohup git branch bad_name"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: nice-prefixed invocation strips the prefix" unwrappedCommandSegments \
  '"nice git branch bad_name"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: time-prefixed invocation strips the prefix" unwrappedCommandSegments \
  '"time git branch bad_name"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: time -f (value-taking format flag) still resolves the real target" unwrappedCommandSegments \
  '"time -f \"%e\" git branch bad_name"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: env-prefixed invocation strips the prefix" unwrappedCommandSegments \
  '"env git branch bad_name"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: env with a leading VAR=value assignment still strips the prefix" unwrappedCommandSegments \
  '"env FOO=bar git branch bad_name"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: env -S (split-string) word-splits its value and resolves the real target" unwrappedCommandSegments \
  '"env -S \"git branch bad_name\""' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: sudo --chdir (value-taking long flag) still resolves the real target" unwrappedCommandSegments \
  '"sudo --chdir /tmp git branch bad_name"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: a glued bare subshell (cmd) strips both parens" unwrappedCommandSegments \
  '"(git branch bad_name)"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: a spaced bare subshell ( cmd ) strips both parens" unwrappedCommandSegments \
  '"( git branch bad_name )"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: a subshell-wrapped wrapper command unwraps both layers" unwrappedCommandSegments \
  '"(sudo git branch bad_name)"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: sudo -u user (value-taking flag) still resolves the real target" unwrappedCommandSegments \
  '"sudo -u root git branch bad_name"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: nice -n value (value-taking flag) still resolves the real target" unwrappedCommandSegments \
  '"nice -n 10 git branch bad_name"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: env -u name (value-taking flag) still resolves the real target" unwrappedCommandSegments \
  '"env -u FOO git branch bad_name"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: doubly-nested bare subshell ((cmd)) resolves after two layers" unwrappedCommandSegments \
  '"((git branch bad_name))"' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: a paren-wrapped command preserves a quoted multi-word argument as one token" unwrappedCommandSegments \
  '"(git commit -m \"a message with spaces\")"' \
  '[["git","commit","-m","a message with spaces"]]'
assert_json "unwrapped: a wrapper-then-shell composition (sudo sh -c ...) is fully unwrapped" unwrappedCommandSegments \
  '"sudo sh -c \"git branch bad_name\""' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: a wrapper-then-eval composition (sudo eval ...) is fully unwrapped" unwrappedCommandSegments \
  '"sudo eval \"git branch bad_name\""' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: env-then-wrapper-value-flag then shell composition is fully unwrapped" unwrappedCommandSegments \
  '"sudo -u root sh -c \"git branch bad_name\""' \
  '[["git","branch","bad_name"]]'
assert_json "unwrapped: a subshell containing a && separator splits into both real commands, parens fully stripped" unwrappedCommandSegments \
  '"(cd /tmp && git branch bad_name)"' \
  '[["cd","/tmp"],["git","branch","bad_name"]]'
assert_json "unwrapped: a subshell containing a ; separator splits into both real commands, parens fully stripped" unwrappedCommandSegments \
  '"(cd /tmp; git branch bad_name)"' \
  '[["cd","/tmp"],["git","branch","bad_name"]]'
assert_json "unwrapped: content after a closing paren group is still processed as its own segment" unwrappedCommandSegments \
  '"(cd /tmp && git branch bad_name) && echo done"' \
  '[["cd","/tmp"],["git","branch","bad_name"],["echo","done"]]'
assert_json "unwrapped: a lone opening paren with no closer is left untouched" unwrappedCommandSegments \
  '"(git branch bad_name"' \
  '[["(git","branch","bad_name"]]'
assert_json "unwrapped: nested eval inside sh -c is unwrapped recursively" unwrappedCommandSegments \
  '"sh -c \"eval \\\"git branch bad_name\\\"\""' \
  '[["git","branch","bad_name"]]'

assert_json "unwrapped: timeout skips its duration" unwrappedCommandSegments \
  '"timeout 5 git branch x"' \
  '[["git","branch","x"]]'
assert_json "unwrapped: timeout skips a value flag and its duration" unwrappedCommandSegments \
  '"timeout -s KILL 5 git branch x"' \
  '[["git","branch","x"]]'
assert_json "unwrapped: timeout skips attached and standalone flags" unwrappedCommandSegments \
  '"timeout --signal=KILL --foreground -k 1 5 git branch x"' \
  '[["git","branch","x"]]'
assert_json "unwrapped: gtimeout is read like timeout" unwrappedCommandSegments \
  '"gtimeout 30 git branch x"' \
  '[["git","branch","x"]]'
assert_json "unwrapped: exec is looked through" unwrappedCommandSegments \
  '"exec git branch x"' \
  '[["git","branch","x"]]'
assert_json "unwrapped: exec -a takes a value" unwrappedCommandSegments \
  '"exec -a name git branch x"' \
  '[["git","branch","x"]]'
assert_json "unwrapped: wrappers compose (nice, timeout, env)" unwrappedCommandSegments \
  '"nice -n 5 timeout 5 env X=1 git branch x"' \
  '[["git","branch","x"]]'
assert_json "unwrapped: timeout with a duration only is kept as it is" unwrappedCommandSegments \
  '"timeout 5"' \
  '[["timeout","5"]]'
assert_json "unwrapped: timeout wrapping a shell string is unwrapped" unwrappedCommandSegments \
  '"timeout 5 sh -c \"git branch x\""' \
  '[["git","branch","x"]]'

assert_json "unwrapped: sudo skips the value of --other-user, --role and --type" unwrappedCommandSegments \
  '"timeout 5 sudo --other-user bob --role r --type t echo x"' \
  '[["echo","x"]]'
assert_json "unwrapped: sudo skips the value of -r and -t" unwrappedCommandSegments \
  '"sudo -r admin -t admin_t echo x"' \
  '[["echo","x"]]'

assert_json "gitInvocation keeps the global options apart" gitInvocation \
  '["git","-C","/a","-c","x=y","--git-dir=/g","commit","--amend"]' \
  '{"globals":["-C","/a","-c","x=y","--git-dir=/g"],"subcommand":"commit","args":["--amend"]}'
assert_json "gitInvocation of a command that is not git is null" gitInvocation '["echo","git","commit"]' 'null'
assert_json "gitInvocation without a subcommand is null" gitInvocation '["git","-C","/a"]' 'null'
assert_json "repositoryOptions keeps only the options that select a repository, in order" repositoryOptions \
  '["-C","/a","-c","x=y","--no-pager","--git-dir=/g","--work-tree","/w","-C","b"]' \
  '["-C","/a","--git-dir=/g","--work-tree","/w","-C","b"]'
assert_json "repositoryOptions of no global option is empty" repositoryOptions '[]' '[]'

depth_exceeded=$(node --input-type=module -e "
  import { UNWRAP_DEPTH_EXCEEDED, unwrappedCommandSegments } from \"$MODULE\";
  let cmd = 'echo done';
  for (let i = 0; i < 9; i++) cmd = 'eval ' + JSON.stringify(cmd);
  const segments = unwrappedCommandSegments(cmd);
  console.log(String(segments[UNWRAP_DEPTH_EXCEEDED] === true));
")
[ "$depth_exceeded" = "true" ] || fail "unwrapped: exceeding MAX_UNWRAP_DEPTH sets the UNWRAP_DEPTH_EXCEEDED signal (got $depth_exceeded)"

shallow_not_exceeded=$(node --input-type=module -e "
  import { UNWRAP_DEPTH_EXCEEDED, unwrappedCommandSegments } from \"$MODULE\";
  const segments = unwrappedCommandSegments('eval \"git branch bad_name\"');
  console.log(String(segments[UNWRAP_DEPTH_EXCEEDED] === undefined));
")
[ "$shallow_not_exceeded" = "true" ] || fail "unwrapped: a shallow eval does not set UNWRAP_DEPTH_EXCEEDED (got $shallow_not_exceeded)"

paren_depth_exceeded=$(node --input-type=module -e "
  import { UNWRAP_DEPTH_EXCEEDED, unwrappedCommandSegments } from \"$MODULE\";
  let cmd = 'git branch bad_name';
  for (let i = 0; i < 9; i++) cmd = '(' + cmd + ')';
  const segments = unwrappedCommandSegments(cmd);
  console.log(String(segments[UNWRAP_DEPTH_EXCEEDED] === true));
")
[ "$paren_depth_exceeded" = "true" ] || fail "unwrapped: exceeding MAX_UNWRAP_DEPTH via nested parens sets UNWRAP_DEPTH_EXCEEDED (got $paren_depth_exceeded)"

echo "PASS: git-command-tokenizer"
