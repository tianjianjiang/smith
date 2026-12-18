# Drives a pi extension with a fake pi and a stub context.
#
# pi_run EXTENSION EVENT_JSON CONTEXT_FIELDS_JSON [ANSWER]: registers the
# extension, calls its tool_call handler with the event, and prints one JSON
# line { result, confirms: [{title, message}], notices: [{message, level}],
# registered: [event names] }. ANSWER is how confirm answers: true (default),
# false or throw. CONTEXT_FIELDS_JSON holds hasUI and cwd, and may hold model,
# commands (what pi.getCommands() returns) and branch (what
# ctx.sessionManager.getBranch() returns). The caller's Orca terminal handle is
# not passed on, so a test never reaches a real coordinator; a test sets
# TEST_ORCA_TERMINAL_HANDLE to give one.
pi_run() {
  ORCA_TERMINAL_HANDLE="${TEST_ORCA_TERMINAL_HANDLE:-}" node --input-type=module -e "
    import register from '$1';
    const handlers = {};
    const [event, fields, answer] = process.argv.slice(1);
    const given = JSON.parse(fields);
    register({ on: (name, handler) => { handlers[name] = handler; }, getCommands: () => given.commands ?? [] });
    const confirms = [];
    const notices = [];
    const ctx = {
      cwd: '/',
      ...given,
      sessionManager: { getBranch: () => given.branch ?? [] },
      ui: {
        confirm: async (title, message) => {
          confirms.push({ title, message });
          if (answer === 'throw') throw new Error('dialog failed');
          return answer !== 'false';
        },
        notify: (message, level) => { notices.push({ message, level }); },
      },
    };
    const result = await handlers.tool_call(JSON.parse(event), ctx);
    console.log(JSON.stringify({ result: result ?? null, confirms, notices, registered: Object.keys(handlers) }));
  " "$2" "$3" "${4:-true}"
}

# pi_steps EXTENSION STEPS_JSON: registers the extension once and runs the steps
# in order, with one fake pi, so that state the extension keeps between events
# shows. STEPS_JSON is a list of { event, payload, fields }: the handler of
# that event name runs with the payload and a context built from the fields as
# for pi_run (plus usage, what ctx.getContextUsage() returns). Prints one JSON
# line: a list with, per step, { result, notices, confirms }.
pi_steps() {
  ORCA_TERMINAL_HANDLE="${TEST_ORCA_TERMINAL_HANDLE:-}" node --input-type=module -e "
    import register from '$1';
    const handlers = {};
    let current = {};
    register({
      on: (name, handler) => { handlers[name] = handler; },
      getCommands: () => current.commands ?? [],
    });
    const out = [];
    for (const step of JSON.parse(process.argv[1])) {
      current = step.fields ?? {};
      const confirms = [];
      const notices = [];
      const ctx = {
        cwd: '/',
        ...current,
        sessionManager: { getBranch: () => current.branch ?? [], getEntries: () => current.branch ?? [] },
        getContextUsage: () => current.usage,
        ui: {
          confirm: async (title, message) => { confirms.push({ title, message }); return true; },
          notify: (message, level) => { notices.push({ message, level }); },
        },
      };
      const result = await handlers[step.event]?.(step.payload, ctx);
      out.push({ result: result ?? null, notices, confirms });
    }
    console.log(JSON.stringify(out));
  " "$2"
}

# pi_tool_result EXTENSION TOOL INPUT_JSON [FIELDS_JSON] [error]: the tool_result
# of one call (its content is one text block, "done") through an extension; prints
# the first step of pi_steps: { result, notices, confirms }.
pi_tool_result() {
  fields=${4:-}
  [ -n "$fields" ] || fields='{}'
  steps=$(node -e 'console.log(JSON.stringify([{ event: "tool_result", payload: { toolName: process.argv[1], toolCallId: "t1", input: JSON.parse(process.argv[2]), content: [{ type: "text", text: "done" }], isError: process.argv[4] === "error" }, fields: JSON.parse(process.argv[3]) }]))' "$2" "$3" "$fields" "${5:-}")
  pi_steps "$1" "$steps" | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>console.log(JSON.stringify(JSON.parse(s)[0])))'
}

# pi_field JSON EXPRESSION: prints a field, for example pi_field "$out" .result.block
pi_field() {
  expression=$2
  case "$expression" in .\[*) expression=${expression#.} ;; esac
  node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{const v=eval("("+s+")"+process.argv[1]);console.log(typeof v==="string"?v:JSON.stringify(v))})' "$expression" <<EOF
$1
EOF
}

# pi_expect NAME EXPECTED_SUBSTRING ACTUAL
pi_expect() {
  printf '%s' "$3" | grep -q -F -e "$2" || { echo "FAIL: $1: expected '$2' in: $3"; exit 1; }
}

# pi_bash_event COMMAND: the tool_call event of a bash call
pi_bash_event() {
  node -e 'console.log(JSON.stringify({ toolName: "bash", toolCallId: "t1", input: { command: process.argv[1] } }))' "$1"
}

# pi_check_advisory_failure EXTENSION NAME TOOL: the tool_result handler of an
# advisory extension whose judging throws changes nothing, says so once while a UI
# exists (NAME: the advisory failed: first line of the error), and says nothing
# without a UI. Exits the test on a failure.
pi_check_advisory_failure() {
  for mode in ui noui; do
    out=$(node --input-type=module -e "
      import register from '$1';
      const handlers = {};
      register({ on: (name, handler) => { handlers[name] = handler; }, getCommands: () => [] });
      const notices = [];
      const event = { toolName: process.argv[2], get input() { throw new Error('boom\\nsecond line'); }, content: [], isError: false };
      const result = await handlers.tool_result(event, { cwd: '/', hasUI: process.argv[1] === 'ui', ui: { notify: (message, level) => notices.push({ message, level }) }, sessionManager: { getBranch: () => [] } });
      console.log(JSON.stringify({ result: result ?? null, notices }));
    " "$mode" "$3") || { echo "FAIL: $2 crashed on a failing advisory"; exit 1; }
    [ "$(pi_field "$out" .result)" = null ] || { echo "FAIL: $2: a failing advisory changes nothing: $out"; exit 1; }
    if [ "$mode" = ui ]; then
      [ "$(pi_field "$out" '.notices[0].message')" = "$2: the advisory failed: boom" ] || { echo "FAIL: $2: the failure notice is wrong: $out"; exit 1; }
    else
      [ "$(pi_field "$out" '.notices.length')" = 0 ] || { echo "FAIL: $2: without a UI nothing is notified: $out"; exit 1; }
    fi
  done
}
