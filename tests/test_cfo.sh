#!/bin/sh
# End-to-end test of cfo with HOST=local: a throwaway HOME plays the server, a fake agent plays the model.
# Covers init, sync, run, wait, status, fetch (report + protected paths), merge, farm (single and sweep), ledger.
#   sh tests/test_cfo.sh
set -u
CFO_HOME=$(cd "$(dirname "$0")/.." && pwd)
CFO="$CFO_HOME/bin/cfo"
T=$(mktemp -d "${TMPDIR:-/tmp}/cfo-test.XXXXXX")
trap 'rm -rf "$T"' EXIT
unset LC_ALL LC_MESSAGES LANG; export CFO_NO_MODEL=1   # a real GPU and its model are not for the tests
export CFO_NO_DEPS=1   # nothing is installed by the tests
export HOME="$T/home" CODEFO_CONFIG_DIR="$T/home/.config/codefo" GIT_CONFIG_NOSYSTEM=1
export CFO_TOOLS=''   # Ponytail and Graphify have their own tests: test_tools.sh
mkdir -p "$HOME"
git config --global user.name tester; git config --global user.email tester@example.invalid
git config --global init.defaultBranch main
pass=0; fail=0
check() { if eval "$2"; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL: $1"; fi; }

# A fake agent: writes a test-passing change, commits, runs the gate, pushes, writes the report.
mkdir -p "$HOME/bin"
cat > "$HOME/bin/fake-agent" <<'EOF'
#!/bin/sh
case "$CFO_PROMPT" in *"Do task"*) ;; *) exit 3 ;; esac
[ -f "$CFO_TASK_FILE" ] || exit 4
sleep "${FAKE_SLEEP:-0}"
echo "value=42" > feature.txt
[ "$CFO_TASK" = bad ] && echo x >> AGENTS.md
git add -A && git commit -qm "Add feature" -m "Agent: fake"
sh -c "$CFO_GATE" > "$WORK/gate.out" 2>&1
git push -q -u origin "agent/$CFO_TASK"
{ echo "# report $CFO_TASK model=${CFO_MODEL:-none} key=${TEST_KEY:+present} proj=${CFO_PROJECT_DIR:-none}"; tail -n 1 "$WORK/gate.out"; } > "$CFO_REPORT"
EOF
chmod +x "$HOME/bin/fake-agent"
# The agent command carries the test folder so AGENT_MATCH never sees a real agent on the same machine.
"$CFO" setup local >/dev/null
printf 'AGENT_CMD=%s\n' "'FAKE_SLEEP=\${FAKE_SLEEP:-0} $HOME/bin/fake-agent'" >> "$CODEFO_CONFIG_DIR/config"

# The project.
P="$T/proj"; mkdir -p "$P"; cd "$P" || exit 1
git init -q; echo "hello" > README.md; git add -A; git commit -qm init
"$CFO" init demo >/dev/null
sed -i.bak "s|^TEST=.*|TEST='grep -q value=42 feature.txt 2>/dev/null \|\| test ! -f feature.txt'|" .codefo/config && rm .codefo/config.bak
cp .codefo/tasks/TEMPLATE.md .codefo/tasks/feat.md; cp .codefo/tasks/TEMPLATE.md .codefo/tasks/bad.md
git add -A; git commit -qm "codefo"
check "init made the bare repo" '[ -d "$HOME/codefo/projects/demo/origin.git" ]'
check "sync clones on the server" '"$CFO" sync | grep -q "server:" && [ -d "$HOME/codefo/projects/demo/repo/.git" ]'

check "run starts the agent" '"$CFO" run feat | grep -q "agent started"'
check "wait returns when done" '"$CFO" wait feat --poll 1 | grep -q "finished, exit 0"'
out=$("$CFO" fetch feat)
check "fetch prints the report and gate" 'printf "%s" "$out" | grep -q "GATE: PASS"'
check "fetch sees no protected paths" 'printf "%s" "$out" | grep -A1 "protected paths" | grep -q "(none)"'
check "the agent commits as CodeFO, whatever git config the server has" '[ "$(git log -1 --format="%an|%cn" codefo/agent/feat)" = "CodeFO|CodeFO" ]'
check "merge stages the branch" '"$CFO" merge feat | grep -q merged && [ -f feature.txt ]'
git commit -qm "Merge feat"

"$CFO" run bad >/dev/null; "$CFO" wait bad --poll 1 >/dev/null
check "the gate fails a protected change" '"$CFO" fetch bad | grep -q "GATE: FAIL"'
check "fetch lists the protected path" '"$CFO" fetch bad | grep -A2 "protected paths" | grep -q AGENTS.md'

# An agent that says 0 and delivers nothing has failed; a report or a branch alone is a result.
cat > "$HOME/bin/lazy-agent" <<'EOF'
#!/bin/sh
case "$CFO_TASK" in
  half) echo x > left.txt ;;
  diag) echo "# diagnosis" > "$CFO_REPORT" ;;
  quiet) echo y > y.txt; git add -A; git commit -qm y; git push -q -u origin "agent/$CFO_TASK" ;;
  crash) exit 5 ;;
  second) [ -f "$HOME/tried" ] && echo "# done at last" > "$CFO_REPORT"; touch "$HOME/tried" ;;
esac
EOF
chmod +x "$HOME/bin/lazy-agent"
cp "$CODEFO_CONFIG_DIR/config" "$T/config.keep"; printf 'AGENT_CMD=%s\n' "'$HOME/bin/lazy-agent'" >> "$CODEFO_CONFIG_DIR/config"
for t in void half diag quiet crash second; do cp .codefo/tasks/TEMPLATE.md "$T/$t.md"; "$CFO" run $t "$T/$t.md" >/dev/null; "$CFO" wait $t --poll 1 > "$T/$t.out"; done
check "exit 0 with no branch and no report is a failure" 'grep -q "task void .*FAILED, nothing delivered" "$T/void.out" && ! grep -q "exit 0" "$T/void.out" && "$CFO" status void | grep -q "FAILED, nothing delivered"'
check "wait says what was left uncommitted" 'grep -Eq "left +1 uncommitted" "$T/half.out" && ! grep -q "uncommitted" "$T/void.out"'
check "a report alone, or a branch alone, is a result" 'grep -q "finished, exit 0" "$T/diag.out" && grep -q "finished, exit 0" "$T/quiet.out"'
check "the agent's own error code is kept" 'grep -q "finished, exit 5" "$T/crash.out"'
"$CFO" wait void --poll 1 >/dev/null
check "a second try that works is all the captain sees fail or finish" 'grep -q "second: lane local delivered nothing.*trying once more" "$T/second.out" && grep -q "task second .*finished, exit 0" "$T/second.out"'
check "only one more try" '[ "$(grep -c "agent started" "$T/void.out")" = 1 ] && grep -q "tried twice" "$T/void.out"'
check "what the first try left uncommitted is kept" 'git -C "$HOME/codefo/projects/demo/origin.git" cat-file -e attempt/half:left.txt'
check "the ledger counts each try as a failure, once" '[ "$(grep -c "void.finished.*exit 97, 0 min, nothing delivered" "$CODEFO_CONFIG_DIR/ledger.tsv")" = 2 ]'
cp "$T/config.keep" "$CODEFO_CONFIG_DIR/config"

check "a missing task file is refused" '! "$CFO" run nope 2>/dev/null'
check "a bad task id is refused" '! "$CFO" run "a b" 2>/dev/null'

out=$("$CFO" farm -- 'echo cores=$JOBS; cat feature.txt')
check "farm runs on MAIN" 'printf "%s" "$out" | grep -q "value=42" && printf "%s" "$out" | grep -q "exit 0"'
out=$("$CFO" farm --sweep 6 -j 3 -- 'test {i} -ne 4')
check "sweep counts failures" 'printf "%s" "$out" | grep -q "sweep: 6 runs, 1 failed"'
check "ledger records tasks" '"$CFO" ledger | grep -q feat'
ln -s "$CFO" "$HOME/bin/cfo-link"
check "cfo works through a symlink" '"$HOME/bin/cfo-link" help | grep -q "farm"'
# Lanes: local (1 slot) and an api lane with 2 slots; the project accepts both.
"$CFO" lane add local --model llama/test >/dev/null
"$CFO" lane add cloud --model google/test-model --slots 2 --api >/dev/null
printf 's3cret value' | "$CFO" secret TEST_KEY >/dev/null
# Agent presets: codex and claude default to their provider's cloud (api); codex --oss runs a model on the machine.
"$CFO" lane add cx --agent codex --slots 2 --servers 'default' >/dev/null
check "lane --agent codex writes a sandboxed codex command" 'grep -q "^KIND=api" "$CODEFO_CONFIG_DIR/lanes/cx.conf" && grep -q "codex exec --sandbox workspace-write --add-dir" "$CODEFO_CONFIG_DIR/lanes/cx.conf"'
"$CFO" lane add ox --agent codex --oss ollama --model qwen3-coder:30b >/dev/null
check "lane --oss is a local lane with the provider" 'grep -q "^KIND=local" "$CODEFO_CONFIG_DIR/lanes/ox.conf" && grep -q -- "--oss --local-provider ollama" "$CODEFO_CONFIG_DIR/lanes/ox.conf"'
"$CFO" lane add cc --agent claude --model haiku >/dev/null
check "lane --agent claude writes a print-mode command" 'grep -q "^KIND=api" "$CODEFO_CONFIG_DIR/lanes/cc.conf" && grep -q "claude -p" "$CODEFO_CONFIG_DIR/lanes/cc.conf"'
check "lanes shows the agent" '"$CFO" lanes | grep "^cx" | grep -q codex'
check "--oss needs codex" '! "$CFO" lane add bad --oss ollama 2>/dev/null'
check "an unknown agent is refused" '! "$CFO" lane add bad --agent zz 2>/dev/null'
check "--agent and --cmd together are refused" '! "$CFO" lane add bad --agent codex --cmd true 2>/dev/null'
check "a bad model name is refused" '! "$CFO" lane add bad --model "a;b" 2>/dev/null'
"$CFO" lane rm cx >/dev/null; "$CFO" lane rm ox >/dev/null; "$CFO" lane rm cc >/dev/null
check "the secret is stored on the server only, mode 600" 'grep -q "^export TEST_KEY=" "$HOME/codefo/secrets.env" && [ "$(ls -l "$HOME/codefo/secrets.env" | cut -c1-10)" = "-rw-------" ] && ! grep -rq s3cret "$CODEFO_CONFIG_DIR"'
for t in p1 p2 p3 p4 p5; do cp .codefo/tasks/TEMPLATE.md .codefo/tasks/$t.md; done
check "a lane the project does not accept is refused" '! "$CFO" run p1 --lane cloud 2>/dev/null'
sed -i.bak "s/^LANES=.*/LANES='local cloud'/" .codefo/config && rm .codefo/config.bak
git add -A; git commit -qm "lanes"
export FAKE_SLEEP=3
check "p1 takes the local lane" '"$CFO" run p1 | grep -q "lane local"'
check "p2 overflows to the api lane" '"$CFO" run p2 | grep -q "lane cloud"'
check "p3 takes the second api slot" '"$CFO" run p3 | grep -q "lane cloud"'
check "p4 is refused: every lane is full" '! "$CFO" run p4 2>/dev/null'
check "the same task cannot run twice" '! "$CFO" run p1 --lane cloud 2>/dev/null'
check "lanes shows the occupancy" '"$CFO" lanes | grep cloud | grep -q "2/2 busy"'
check "three agents finish in parallel" '"$CFO" wait p1 p2 p3 --poll 1 | grep -c "exit 0" | grep -q 3'
unset FAKE_SLEEP
check "the api lane passed its model and the secret" '"$CFO" fetch p2 | grep -q "model=google/test-model key=present"'
check "the agent knows its project folder (codex --add-dir)" '"$CFO" fetch p2 | grep -q "proj=/.*/home/codefo/projects/demo\$"'
check "each task had its own worktree" '[ -d "$HOME/codefo/projects/demo/tasks/p2" ] && [ -d "$HOME/codefo/projects/demo/tasks/p3" ]'
check "slots free again after the run" '"$CFO" lanes | grep cloud | grep -q "0/2 busy"'
for t in q1 q2; do cp .codefo/tasks/TEMPLATE.md .codefo/tasks/$t.md; done; git add -A; git commit -qm "q tasks"
FAKE_SLEEP=6 "$CFO" run q2 --lane cloud >/dev/null; FAKE_SLEEP=1 "$CFO" run q1 --lane local >/dev/null
out=$("$CFO" wait q2 q1 --any --poll 1)
check "wait --any returns at the first task to end, named" 'printf "%s" "$out" | grep -q "task q1 .*finished" && ! printf "%s" "$out" | grep -q "task q2"'
out=$("$CFO" wait q2 q1 --poll 1)
check "wait prints every task as it ends" '[ "$(printf "%s\n" "$out" | grep -c finished)" -eq 2 ]'
check "wait refuses a task with no run and no task file" '! "$CFO" wait nosuch --poll 1 2>/dev/null'
# Dependencies: d2 needs d1 merged; d3 is independent.
cp .codefo/tasks/TEMPLATE.md .codefo/tasks/d1.md; cp .codefo/tasks/TEMPLATE.md .codefo/tasks/d3.md
{ echo "Depends on: d1"; cat .codefo/tasks/TEMPLATE.md; } > .codefo/tasks/d2.md
git add -A; git commit -qm "dep tasks"
check "run refuses a task whose dependency is not merged" '! "$CFO" run d2 2>/dev/null'
check "queue refuses a dependency that is nowhere" '{ echo "Depends on: zz"; cat .codefo/tasks/TEMPLATE.md; } > .codefo/tasks/d4.md && ! "$CFO" queue d4 --poll 1 2>/dev/null'
rm -f .codefo/tasks/d4.md
"$CFO" queue d1 d2 d3 --poll 1 > "$T/queue.out" 2>&1 & qpid=$!
"$CFO" wait d1 d3 --poll 1 >/dev/null
check "independent tasks start without waiting for each other" '"$CFO" status d3 | grep -q finished'
check "the dependent task waits until its dependency is merged" 'grep -q "d2 waits for d1" "$T/queue.out" && ! "$CFO" status d2 | grep -q "running\|finished"'
"$CFO" fetch d1 >/dev/null && "$CFO" merge d1 >/dev/null
"$CFO" wait d2 --poll 1 >/dev/null; wait $qpid
check "after the merge the queue starts the dependent task" '"$CFO" status d2 | grep -q "finished, exit 0"'
check "stop ends a running task" 'FAKE_SLEEP=30 "$CFO" run p5 >/dev/null && "$CFO" stop p5 | grep -q stopped && "$CFO" lanes | grep local | grep -q "0/1"'
# A sandboxed agent (codex) cannot write .git: with COMMIT=cfo, CodeFO commits and pushes what it leaves.
printf '#!/bin/sh\necho edited > "sandboxed-$CFO_TASK.txt"\necho more >> README.md\nsh -c "$CFO_GATE" > "$WORK/sbx-gate.out" 2>&1\n{ echo "# report $CFO_TASK"; tail -n 1 "$WORK/sbx-gate.out"; } > "$CFO_REPORT"\n' > "$HOME/bin/edit-only"; chmod +x "$HOME/bin/edit-only"
"$CFO" lane add sbx --cmd "$HOME/bin/edit-only" >/dev/null; echo COMMIT=cfo >> "$CODEFO_CONFIG_DIR/lanes/sbx.conf"
sed -i.bak "s/^LANES=.*/LANES='local cloud sbx'/" .codefo/config && rm .codefo/config.bak
cp .codefo/tasks/TEMPLATE.md .codefo/tasks/p6.md; git add -A; git commit -qm "sandbox lane"
"$CFO" run p6 --lane sbx >/dev/null; "$CFO" wait p6 --poll 1 >/dev/null
check "CodeFO commits a sandboxed agent's changes" '"$CFO" fetch p6 >/dev/null && git show codefo/agent/p6 --stat | grep -q "sandboxed-p6.txt"'
out=$("$CFO" fetch p6)
check "a sandboxed agent's own gate allows its uncommitted edits" 'printf "%s" "$out" | sed -n "/--- report/,/--- CodeFO gate/p" | grep -q "GATE: PASS"'
check "CodeFO runs the gate after its commit and fetch shows it" 'printf "%s" "$out" | grep -A4 "CodeFO gate (after its commit)" | grep -q "GATE: PASS"'
check "doctor passes locally" '"$CFO" doctor | grep -q "ssh: ok"'

# Several servers, setups, distributed farm, per-GPU instances: their own suite, run from here too.
check "the multi-server suite passes" 'sh "$CFO_HOME/tests/test_multi.sh" > "$T/multi.log" 2>&1 || { tail -n 20 "$T/multi.log"; false; }'

echo "cfo tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
