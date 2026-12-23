#!/bin/sh
# End-to-end test of several servers: two (later three) aliases with HOST=local and their own REMOTE_ROOT play the
# servers, a fake agent plays the model. Covers input validation, server registry, setups, scheduling, queue,
# task routing, distributed farm and per-GPU model instances.
#   sh tests/test_multi.sh
set -u
CFO_HOME=$(cd "$(dirname "$0")/.." && pwd)
CFO="$CFO_HOME/bin/cfo"
T=$(mktemp -d "${TMPDIR:-/tmp}/cfo-multi.XXXXXX")
trap 'rm -rf "$T"' EXIT
unset LC_ALL LC_MESSAGES LANG; export CFO_NO_MODEL=1   # a real GPU and its model are not for the tests
export CFO_NO_DEPS=1   # nothing is installed by the tests
export HOME="$T/home" CODEFO_CONFIG_DIR="$T/home/.config/codefo" GIT_CONFIG_NOSYSTEM=1
export CFO_TOOLS=''   # Ponytail and Graphify have their own tests: test_tools.sh
mkdir -p "$HOME/bin"
git config --global user.name tester; git config --global user.email tester@example.invalid
git config --global init.defaultBranch main
pass=0; fail=0
check() { if eval "$2"; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL: $1"; fi; }

# The fake agent reports where it ran (its worktree path names the server root) and the model port it was given.
cat > "$HOME/bin/fake-agent" <<'EOF'
#!/bin/sh
sleep "${FAKE_SLEEP:-0}"
echo "value=42" > "feature-$CFO_TASK.txt"
git add -A && git commit -qm "Add feature $CFO_TASK"
git push -q -u origin "agent/$CFO_TASK"
echo "# report $CFO_TASK port=${CFO_LLM_PORT:-none} slot=${CFO_SLOT:-none} dir=$(pwd)" > "$CFO_REPORT"
EOF
chmod +x "$HOME/bin/fake-agent"
"$CFO" setup local >/dev/null
printf 'AGENT_CMD=%s\n' "'FAKE_SLEEP=\${FAKE_SLEEP:-0} $HOME/bin/fake-agent'" >> "$CODEFO_CONFIG_DIR/config"

P="$T/proj"; mkdir -p "$P"; cd "$P" || exit 1
git init -q; echo "hello" > README.md; git add -A; git commit -qm init
"$CFO" init demo >/dev/null
sed -i.bak "s|^TEST=.*|TEST=true|" .codefo/config && rm .codefo/config.bak
for t in t1 t2 t3 t4 t5 t6 g1 g2; do cp .codefo/tasks/TEMPLATE.md .codefo/tasks/$t.md; done
git add -A; git commit -qm codefo

# ---- validation: a task id never reaches a shell unchecked ----
for c in log wait stop fetch status; do
  check "$c refuses a task id with shell characters" '! "$CFO" $c "x;touch $T/pwned-$c" >/dev/null 2>&1 && [ ! -e "$T/pwned-$c" ]'
done

# ---- server registry ----
export CFO_CONNECT_TIMEOUT=2
"$CFO" server add a local --root codefo-a --slots 1 >/dev/null
"$CFO" server add b local --root codefo-b --slots 1 >/dev/null
touch "$HOME/nokey"
"$CFO" server add dead nobody@192.0.2.1 --key "$HOME/nokey" >/dev/null   # TEST-NET-1: never answers
check "server add refuses a bad alias" '! "$CFO" server add "a;b" local >/dev/null 2>&1'
check "server add refuses a bad slot count" '! "$CFO" server add e local --slots x >/dev/null 2>&1'
out=$("$CFO" servers 2>&1); rc=$?
check "servers lists a and b up" 'printf "%s\n" "$out" | grep "^a " | grep -q " up " && printf "%s\n" "$out" | grep "^b " | grep -q " up "'
check "an unreachable server shows down, the others still answer" '[ $rc -eq 0 ] && printf "%s\n" "$out" | grep "^dead " | grep -q " down"'
check "servers reports the cpus" 'printf "%s\n" "$out" | grep "^a " | grep -Eq "cpus [0-9]+"'
"$CFO" server rm dead >/dev/null
check "server rm forgets it" '! "$CFO" servers | grep -q "^dead "'

# ---- setups ----
check "use with no setups says so" '"$CFO" use | grep -q "no setups"'
"$CFO" setups new duo --servers "a b" >/dev/null
check "setups new writes the file" '[ -f .codefo/setups/duo.conf ] && grep -q "^SERVERS=.a b." .codefo/setups/duo.conf'
check "use refuses an unknown setup" '! "$CFO" use nope 2>/dev/null'
check "use duo records it in the project config" '"$CFO" use duo >/dev/null && grep -q "^USE=duo" .codefo/config'
check "use lists and marks the active setup" '"$CFO" use | grep -q "^\* duo"'
"$CFO" setups new bad --servers "a zzz" >/dev/null
check "a setup naming an unknown server fails clearly" 'CFO_USE=bad "$CFO" sync 2>&1 | grep -q "zzz"'
rm .codefo/setups/bad.conf
git add -A; git commit -qm setups
check "init prepares every server of the setup" '"$CFO" init demo >/dev/null && [ -d "$HOME/codefo-a/projects/demo/origin.git" ] && [ -d "$HOME/codefo-b/projects/demo/origin.git" ]'
check "sync reaches both servers" '"$CFO" sync >/dev/null && [ -d "$HOME/codefo-a/projects/demo/repo/.git" ] && [ -d "$HOME/codefo-b/projects/demo/repo/.git" ]'

# ---- scheduling, queue, routing ----
export FAKE_SLEEP=3
r1=$("$CFO" run t1); r2=$("$CFO" run t2)
check "two tasks land on different servers" 'printf "%s\n%s" "$r1" "$r2" | grep -q " on a" && printf "%s\n%s" "$r1" "$r2" | grep -q " on b"'
check "a third task is refused while every slot is busy" '! "$CFO" run t3 2>/dev/null'
"$CFO" queue t3 --poll 1 > "$T/queue.out" 2>&1 &
qpid=$!
check "wait finds each task's server" '[ "$("$CFO" wait t1 t2 --poll 1 | grep -c "exit 0")" -eq 2 ]'
wait $qpid
check "queue starts the task once a slot is free" 'grep -q "agent started: t3" "$T/queue.out"'
check "the queued task finishes" '"$CFO" wait t3 --poll 1 | grep -q "exit 0"'
unset FAKE_SLEEP
on_b=$(printf "%s\n%s\n" "$r1" "$r2" | sed -n "s/.*agent started: \([^ ]*\) on b.*/\1/p")
check "fetch finds the task's server by itself" '"$CFO" fetch "$on_b" | grep -q "dir=.*/codefo-b/projects/demo/tasks/$on_b"'
check "the fetched commit is by CodeFO" '[ "$(git log -1 --format=%an "codefo/agent/$on_b")" = CodeFO ]'
check "merge stages a task that ran on b" '"$CFO" merge "$on_b" | grep -q merged && [ -f "feature-$on_b.txt" ]'
git commit -qm "merge $on_b"
check "status reports a task on its server" '"$CFO" status t3 | grep -q "task t3.*finished"'
check "log reads the task's server" '"$CFO" log t1 >/dev/null'
check "--on forces the server" '"$CFO" run t4 --on b | grep -q " on b" && "$CFO" wait t4 --poll 1 >/dev/null'
check "the ledger records lane and server" '"$CFO" ledger | grep t4 | grep -q "local@b"'
check "run --on an unknown server fails" '! "$CFO" run t5 --on zzz 2>/dev/null'
export FAKE_SLEEP=3
"$CFO" run t5 > "$T/o5" 2>&1 & p5=$!
"$CFO" run t6 > "$T/o6" 2>&1; wait $p5
check "two runs at the same moment take different servers" 'cat "$T/o5" "$T/o6" | grep -q " on a" && cat "$T/o5" "$T/o6" | grep -q " on b"'
"$CFO" wait t5 t6 --poll 1 >/dev/null
unset FAKE_SLEEP
check "status lists every server of the setup" 'out=$("$CFO" status); printf "%s" "$out" | grep -q "^== a" && printf "%s" "$out" | grep -q "^== b"'

# ---- distributed farm ----
out=$("$CFO" farm --sweep 10 -- 'test {i} -ne 7')
check "a sweep over two servers counts every run" 'printf "%s" "$out" | grep -q "sweep: 10 runs, 1 failed"'
check "the failed run is named with its server" 'printf "%s" "$out" | grep -Eq "failed: run 7 \((a|b)\)"'
id=$(printf "%s\n" "$out" | sed -n "s/^farm \([^ ]*\) .*/\1/p" | head -1)
check "both servers ran part of the sweep" 'ls "$HOME/codefo-a/projects/demo/farm/$id/"run-*.log >/dev/null 2>&1 && ls "$HOME/codefo-b/projects/demo/farm/$id/"run-*.log >/dev/null 2>&1'
"$CFO" farm-get "$id" "$T/got" >/dev/null
check "farm-get collects the runs of every server" '[ "$(ls "$T/got"/run-*.log | wc -l | tr -d " ")" -eq 10 ]'
check "a sweep smaller than the server count still runs" '"$CFO" farm --sweep 1 -- true | grep -q "sweep: 1 runs, 0 failed"'
check "a single farm command runs where --on says" '"$CFO" farm --on b -- "pwd" | grep -q "codefo-b/projects/demo/farm"'

# A server's answers are data: a probe that returns shell code never runs it here.
mkdir -p "$T/evil"; printf '#!/bin/sh\necho "x[\$(touch %s/pwned-probe)]"\n' "$T" > "$T/evil/getconf"; chmod +x "$T/evil/getconf"
PATH="$T/evil:$PATH" "$CFO" farm --sweep 2 -- true >/dev/null 2>&1
check "probe values never reach shell arithmetic" '[ ! -e "$T/pwned-probe" ]'
check "a server that answers garbage shows a number" 'PATH="$T/evil:$PATH" "$CFO" servers | grep "^a " | grep -Eq "cpus [0-9]+ "'

# ---- one model instance per GPU ----
"$CFO" server add c local --root codefo-c --gpus 2 >/dev/null
"$CFO" setups new gpu --servers c >/dev/null
export CFO_USE=gpu FAKE_SLEEP=3
"$CFO" init demo >/dev/null
check "a 2-GPU server takes two agents" '"$CFO" run g1 >/dev/null && "$CFO" run g2 >/dev/null'
"$CFO" wait g1 g2 --poll 1 >/dev/null
unset FAKE_SLEEP
check "each agent got its own model instance" '"$CFO" fetch g1 | grep -q "port=8080 slot=0" && "$CFO" fetch g2 | grep -q "port=8081 slot=1"'
unset CFO_USE
# A model CodeFO does not start (Ollama, LM Studio) takes tasks only while it answers.
"$CFO" server add mac local --root codefo-mac --managed no --port 18499 --roles agent >/dev/null
"$CFO" setups new crew --servers mac --lanes local >/dev/null
CFO_USE=crew "$CFO" init demo >/dev/null
check "an unmanaged model that does not answer gets no task" '! CFO_USE=crew "$CFO" run t1 >/dev/null 2>&1'
if command -v python3 >/dev/null 2>&1; then
  python3 -c 'import http.server
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s): s.send_response(200); s.end_headers(); s.wfile.write(b"{}")
    def log_message(s,*a): pass
http.server.HTTPServer(("127.0.0.1",18499),H).serve_forever()' & fake=$!; sleep 1
  check "an unmanaged model that answers takes the task" 'CFO_USE=crew "$CFO" run t1 | grep -q "on mac"'
  CFO_USE=crew "$CFO" wait t1 --poll 1 >/dev/null; kill $fake
fi
for f in "$CFO_HOME"/server/llm/*.sh; do check "$(basename "$f") parses" 'sh -n "$f"'; done
# The server scripts start one model instance per GPU in GPUS, on PORT, PORT+1, … (a fake llama-server answers /health).
if command -v python3 >/dev/null 2>&1; then
  L="$T/llm"; mkdir -p "$L"; cp "$CFO_HOME"/server/llm/*.sh "$L/"
  cat > "$L/fake-llama-server" <<'EOF2'
#!/bin/sh
all="$*"
while [ $# -gt 0 ]; do case "$1" in --port) port=$2; shift 2 ;; *) shift ;; esac; done
echo "$all" >> "$(dirname "$0")/args"
echo "${CUDA_VISIBLE_DEVICES:-none} $port" >> "$(dirname "$0")/instances"
exec python3 -c 'import http.server,sys
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s): s.send_response(200); s.end_headers(); s.wfile.write(b"{\"status\":\"ok\"}")
    def log_message(s,*a): pass
http.server.HTTPServer(("127.0.0.1",int(sys.argv[1])),H).serve_forever()' "$port"
EOF2
  chmod +x "$L/fake-llama-server"; touch "$L/model.gguf"
  printf 'MODEL=%s\nALIAS=m\nHOST=127.0.0.1\nPORT=18480\nCTX=1024\nSLOTS=1\nSERVER_BIN=%s\nEXTRA=\nSPEC="--spec-type ngram-mod"\nGPUS="0 1"\n' "$L/model.gguf" "$L/fake-llama-server" > "$L/llm.conf"
  check "start.sh starts one instance per GPU" '"$L/start.sh" >/dev/null && grep -qx "0 18480" "$L/instances" && grep -qx "1 18481" "$L/instances"'
  check "start.sh passes SPEC to llama-server" 'grep -q -- "--spec-type ngram-mod" "$L/args"'
  check "start.sh leaves running instances alone" '"$L/start.sh" | grep -c already | grep -qx 2'
  check "status.sh reports every instance" '[ "$("$L/status.sh" | grep -c "running on")" -eq 2 ]'
  check "stop.sh stops every instance" '"$L/stop.sh" >/dev/null; sleep 1; ! curl -sf http://127.0.0.1:18480/health >/dev/null && ! curl -sf http://127.0.0.1:18481/health >/dev/null'
fi

echo "cfo multi-server tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
