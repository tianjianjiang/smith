# Spec: heredoc-guard for pi

> The why is in `intent.md`; the decision is in
> `docs/smith-git/scripts/lib/incomplete-heredocs.mjs/adr/`. The code is
> `smith-ctx-pi/scripts/heredoc-guard.mjs`; the test is
> `tests/smith-ctx-pi/scripts/heredoc-guard.sh`, over the table
> `tools/test/fixtures/smith-git/scripts/lib/incomplete-heredocs/commands.tsv`.

## §block

**EARS**: When a `tool_call` of the tool `bash` holds a command that the core
judges, the extension shall return `block` with the core's reason, whether or
not `ctx.hasUI` is true, and shall open no dialog.

**GWT**:
- Given the event `bash` with `cat > f.md <<EOF`, a newline and `EOF`
- When the handler runs with `hasUI` true and with `hasUI` false
- Then both return `block` true with the core's reason word for word, and no
  `confirm` was called.

## §notify

**EARS**: While `ctx.hasUI` is true and a call is blocked, the extension shall
show one `ctx.ui.notify` line `heredoc-guard blocked: «finding» («delimiter»)`
at level `warning`.

**GWT**:
- Given an empty heredoc with delimiter `EOF` and `hasUI` true
- When the handler runs
- Then `notify` received `heredoc-guard blocked: empty heredoc (EOF)` and
  `warning`; with `hasUI` false it was not called.

## §allow

**EARS**: The extension shall not block or notify for a command the core
passes, for a call of another tool, or for input that holds no command string.

**GWT**:
- Given every `allow` case of the table, a `read` call, and `bash` with no
  command or a number
- When the handler runs
- Then it returns nothing.

## §failure

**EARS**: When the handler fails, the extension shall block with a reason that
starts `heredoc-guard: the guard failed` and holds the first line of the
error.

**GWT**:
- Given an event whose `input` throws `boom` and a second line
- When the handler runs
- Then it returns `block` true, a reason with `boom` and none of the second
  line.

## §loads

**EARS**: Pi's own loader shall load the extension and find a `tool_call`
handler.

**GWT**:
- Given pi on `PATH`
- When the test loads the file with `tools/test/helpers/pi-loader.sh`
- Then it loads; the check is skipped only when pi is not installed.
