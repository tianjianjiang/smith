# Drives a pi extension with a fake pi and a stub context.
#
# pi_run EXTENSION EVENT_JSON CONTEXT_FIELDS_JSON [ANSWER]: registers the
# extension, calls its tool_call handler with the event, and prints one JSON
# line { result, confirms: [{title, message}], notices: [{message, level}],
# registered: [event names] }. ANSWER is how confirm answers: true (default),
# false or throw. CONTEXT_FIELDS_JSON holds hasUI and cwd, and may hold model,
# commands (what pi.getCommands() returns) and branch (what
# ctx.sessionManager.getBranch() returns).
pi_run() {
  node --input-type=module -e "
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

# pi_field JSON EXPRESSION: prints a field, for example pi_field "$out" .result.block
pi_field() {
  node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{const v=eval("("+s+")"+process.argv[1]);console.log(typeof v==="string"?v:JSON.stringify(v))})' "$2" <<EOF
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
