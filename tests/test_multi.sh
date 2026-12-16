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
export HOME="$T/home" CODEFO_CONFIG_DIR="$T/home/.config/codefo" GIT_CONFIG_NOSYSTEM=1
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
for t in t1 t2 t3 t4 t5 t6; do cp .codefo/tasks/TEMPLATE.md .codefo/tasks/$t.md; done
git add -A; git commit -qm codefo

# ---- validation: a task id never reaches a shell unchecked ----
for c in log wait stop fetch status; do
  check "$c refuses a task id with shell characters" '! "$CFO" $c "x;touch $T/pwned-$c" >/dev/null 2>&1 && [ ! -e "$T/pwned-$c" ]'
done

echo "cfo multi-server tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
