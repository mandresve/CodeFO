#!/bin/sh
# What a project needs is installed, what runs leave behind goes, and CodeFO updates itself. A throwaway HOME, a local "server" and
# fake downloads; no network.
#   sh tests/test_care.sh
set -u
CFO_HOME=$(cd "$(dirname "$0")/.." && pwd)
T=$(cd "$(mktemp -d "${TMPDIR:-/tmp}/cfo-care.XXXXXX")" && pwd -P)
trap 'rm -rf "$T"' EXIT
unset LC_ALL LC_MESSAGES LANG WORK; export CFO_NO_MODEL=1
export HOME="$T/home" CODEFO_CONFIG_DIR="$T/home/.config/codefo" GIT_CONFIG_NOSYSTEM=1 CFO_INTERACTIVE=no CFO_TOOLS=''
mkdir -p "$HOME" "$T/bin" "$T/tmp"; export TMPDIR="$T/tmp"
# A PATH with the system's tools but never its node: /usr/bin has one on some Linux machines.
for d in /usr/bin /bin /usr/sbin /sbin; do for f in "$d"/*; do case "${f##*/}" in node|npm|npx|nodejs|brew|apt|dnf|sudo) ;; *) [ -e "$T/bin/${f##*/}" ] || ln -s "$f" "$T/bin/${f##*/}" ;; esac; done; done
export PATH="$T/bin" CFO_SYSTEM_BIN=/nonexistent
git config --global user.name tester; git config --global user.email tester@example.invalid; git config --global init.defaultBranch main
git config --global protocol.file.allow always; git config --global maintenance.auto false; git config --global gc.auto 0
pass=0; fail=0
check() { if eval "$2"; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL: $1"; fi; }
sum() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
CFO="$CFO_HOME/bin/cfo"; NODE="$HOME/codefo/node/bin/node"; S="$HOME/codefo/projects/web"

# ---- Node: the newest LTS line that runs, checked ----
os=$(uname -s | tr 'A-Z' 'a-z'); case "$(uname -m)" in x86_64|amd64) cpu=x64 ;; *) cpu=arm64 ;; esac
D="$T/dist"; mkdir -p "$D"; export CFO_NODE_DIST="file://$D"
printf 'version\tdate\tfiles\tnpm\tlts\tsecurity\nv27.1.0\tx\tx\t1\t-\tx\nv26.3.0\tx\tx\t1\tNew\tx\nv24.9.0\tx\tx\t1\tMid\tx\nv24.8.0\tx\tx\t1\tMid\tx\nv18.1.0\tx\tx\t1\tOld\tx\n' > "$D/index.tab"
dist() {   # dist VERSION EXIT
  n="node-v$1-$os-$cpu"; mkdir -p "$T/m/$n/bin" "$D/v$1"
  printf '#!/bin/sh\necho v%s; exit %s\n' "$1" "$2" > "$T/m/$n/bin/node"; printf '#!/bin/sh\necho 11.2.0\n' > "$T/m/$n/bin/npm"; cp "$T/m/$n/bin/npm" "$T/m/$n/bin/npx"
  chmod +x "$T/m/$n/bin/"*; tar czf "$D/v$1/$n.tar.gz" -C "$T/m" "$n"; echo "$(sum "$D/v$1/$n.tar.gz")  $n.tar.gz" > "$D/v$1/SHASUMS256.txt"
}
dist 26.3.0 1; dist 24.9.0 0; dist 18.1.0 0
"$CFO" server add here local >/dev/null
mkdir "$T/web"; cd "$T/web" || exit 1; git init -q
echo '{"name":"web","engines":{"node":">=20.5"},"scripts":{"test":"true"}}' > package.json; printf 'build/\nnode_modules/\n__pycache__/\n*.o\n' > .gitignore; git add -A; git commit -qm init
out=$(CFO_NO_DEPS=1 "$CFO" deps 2>&1); rc=$?
check "with --check or CFO_NO_DEPS nothing is installed, and it fails" '[ $rc != 0 ] && [ ! -e "$NODE" ] && printf "%s" "$out" | grep -q "no .codefo/config"'
cp "$D/v24.9.0/SHASUMS256.txt" "$T/sums"; sed 's/^..../0000/' "$T/sums" > "$D/v24.9.0/SHASUMS256.txt"
out=$(sh "$CFO_HOME/server/setup/get.sh" node "$T/x/node" 20.5 2>&1); rc=$?
check "a download that does not match is refused, and leaves nothing" '[ $rc != 0 ] && printf "%s" "$out" | grep -q "SHA-256" && [ -z "$(ls -A "$T/x")" ]'
cp "$T/sums" "$D/v24.9.0/SHASUMS256.txt"
check "no version is new enough: it says so" '! sh "$CFO_HOME/server/setup/get.sh" node "$T/x/node" 40.0 2>/dev/null'
out=$("$CFO" init --yes --test true 2>&1)
check "init on a project that has code installs Node: the newest LTS that runs here" '[ "$("$NODE" --version)" = v24.9.0 ] && printf "%s" "$out" | grep -q "installing Node on this machine"'
check "and leaves it for the captain, who had none" '[ "$("$HOME/.local/bin/npm" --version)" = 11.2.0 ]'
check "nothing is left of the download" '[ "$(ls "$HOME/codefo" | grep -c "node.new")" = 0 ]'
check "deps has nothing more to do" '"$CFO" deps | grep -q "everything it needs is there" && "$CFO" deps | grep -q "needs: node 20.5,npm 6.0"'
check "the farm finds that Node" '"$CFO" farm -- "node --version" | grep -q "v24.9.0"'
sleep 1; check "a run whose reader goes away cleans up too" '[ -z "$(ls -d "$S"/farm/*/src 2>/dev/null)" ] && [ -z "$(ls "$HOME/codefo/tmp")" ]'
rm -rf "$HOME/codefo/node"; echo "NEEDS='node 20.5, nothere 3.1'" >> .codefo/config; out=$("$CFO" deps --check 2>&1)
check "--check only says" '[ ! -e "$NODE" ] && printf "%s" "$out" | grep -q "no node, and this project needs 20.5"'
out=$("$CFO" deps 2>&1); rc=$?
check "NEEDS of the config wins; what cannot be installed is said, the rest is" '[ $rc = 1 ] && [ -x "$NODE" ] && printf "%s" "$out" | grep -q "no nothere, and this project needs 3.1"'
check "doctor says it too, and installs nothing" 'rm -rf "$HOME/codefo/node"; "$CFO" doctor 2>&1 | grep -q "no node" && [ ! -e "$NODE" ]'
sed -i.b '/nothere/d' .codefo/config; rm .codefo/config.b; "$CFO" deps >/dev/null 2>&1; git add -A; git commit -qm cfo -q

# ---- what a task leaves ----
cat > "$HOME/agent.sh" <<'E2'
mkdir -p build node_modules/x "$WORK/cmake-1"; echo o > build/o; echo m > node_modules/x/m; echo k > "$WORK/cmake-1/k"; echo ok > "$WORK/t.log"; echo j > "$TMPDIR/junk"
echo "$TMPDIR" > "$HOME/tmpdir"; echo "$npm_config_cache" > "$HOME/npmcache"; ls "$S_OLD" > "$HOME/seen" 2>&1
echo "$CFO_TASK" > "made-$CFO_TASK.txt"; echo unsaved > note.txt; git add made-*; git commit -qm work; git push -q origin "agent/$CFO_TASK"; echo report > "$CFO_REPORT"; sleep "${NAP:-0}"
E2
"$CFO" lane add w --local --cmd "S_OLD=$S/tasks/old/build sh $HOME/agent.sh" --slots 3 >/dev/null; "$CFO" lane add slow --local --cmd "NAP=30 sh $HOME/agent.sh" --slots 3 >/dev/null
sed -i.b "s/^LANES=.*/LANES='w slow'/" .codefo/config; rm .codefo/config.b
for t in one slow; do printf '# Task `%s`: x\n\nSize: small\n' $t > .codefo/tasks/$t.md; done; git add -A; git commit -qm specs; "$CFO" sync >/dev/null
# What an older CodeFO, or a run that was cut, left: a worktree with builds, a farm checkout, temporary files, a build folder.
git -C "$S/repo" worktree add -q -b agent/old "$S/tasks/old"; mkdir "$S/tasks/old/build"; dd if=/dev/zero of="$S/tasks/old/build/big" bs=1024 count=3000 2>/dev/null; echo mine > "$S/tasks/old/new.txt"
mkdir -p "$S/farm/cut/src" "$S/work/cmake-9" "$HOME/codefo/tmp/999999" "$S/tasks/nogit/build"; echo 999999 > "$S/farm/cut/pid"; echo l > "$S/farm/cut/run.log"; echo l > "$S/work/agent-old.log"
before=$(find "$S" -type f | grep -v '\.git/' | sort | cksum); out=$("$CFO" tidy)
check "tidy says what the runs left and removes nothing" 'printf "%s" "$out" | grep -q "on here: caches and builds of runs that ended, .* would be removed" && [ "$(find "$S" -type f | grep -v "\.git/" | sort | cksum)" = "$before" ]'
out=$("$CFO" run slow --lane slow); sleep 1
"$CFO" run one --lane w >/dev/null; "$CFO" wait one --poll 1 >/dev/null
check "before a run the leftovers go, and it says how much" 'printf "%s" "$out" | grep -q "cleaned 2 MB of earlier runs on here" && grep -qi "no such" "$HOME/seen" && [ ! -e "$S/farm/cut/src" ] && [ ! -e "$S/work/cmake-9" ] && [ ! -e "$HOME/codefo/tmp/999999" ]'
check "logs, files that are not ignored and folders without git stay" '[ -f "$S/farm/cut/run.log" ] && [ -f "$S/work/agent-old.log" ] && [ -f "$S/tasks/old/new.txt" ] && [ -d "$S/tasks/nogit/build" ]'
check "a task that ended leaves no builds, dependencies or temporary files" '[ ! -e "$S/tasks/one/build" ] && [ ! -e "$S/tasks/one/node_modules" ] && [ ! -e "$S/scratch/one/cmake-1" ] && [ ! -e "$(cat "$HOME/tmpdir")" ]'
check "and keeps its work, its log and its report" '[ -f "$S/tasks/one/made-one.txt" ] && [ -f "$S/tasks/one/note.txt" ] && [ -f "$S/scratch/one/t.log" ] && [ -s "$S/work/agent-report-one.md" ]'
check "a task still at work is not touched" '[ -f "$S/tasks/slow/build/o" ] && [ -f "$S/scratch/slow/cmake-1/k" ] && [ -n "$(ls "$HOME/codefo/tmp")" ]'
check "downloads go to the project's cache" '[ "$(cat "$HOME/npmcache")" = "$S/cache/npm" ]'
dd if=/dev/zero of="$S/cache/big" bs=1024 count=2000 2>/dev/null; CFO_CACHE_MB=1 "$CFO" farm -- true >/dev/null
check "the cache stays while something runs" '[ -f "$S/cache/big" ]'
"$CFO" stop slow >/dev/null
check "a stopped task is cleaned" '[ ! -e "$S/tasks/slow/build" ] && [ ! -e "$S/scratch/slow/cmake-1" ]'
"$CFO" farm -- true >/dev/null; check "a cache under the limit stays" '[ -f "$S/cache/big" ]'
CFO_CACHE_MB=1 "$CFO" farm -- true >/dev/null; check "one over it goes" '[ ! -e "$S/cache/big" ]'

# ---- the farm ----
out=$("$CFO" farm -- 'echo j > "$TMPDIR/j"; mkdir "$WORK/cmake-2"; echo r > "$WORK/result"; echo $TMPDIR; exit 3'); id=$(printf '%s\n' "$out" | sed -n 's/^farm \([^ ]*\) .*/\1/p')
check "a farm run that fails leaves its log and results, and nothing else" 'printf "%s" "$out" | grep -q "exit 3" && [ "$(cd "$S/farm/$id" && find . -type f | sort | tr "\n" " ")" = "./pid ./run.log ./work/result " ] && [ ! -e "$S/farm/$id/work/cmake-2" ] && [ ! -e "$(head -1 "$S/farm/$id/run.log")" ]'
git add -A; git commit -qm x -q --allow-empty; sed "s/^SETUP=.*/SETUP='exit 7'/" .codefo/config > "$T/c"; cp .codefo/config "$T/keep"; cp "$T/c" .codefo/config
"$CFO" farm -- true >/dev/null 2>&1; cp "$T/keep" .codefo/config
check "nor one whose SETUP fails" '[ -z "$(ls -d "$S"/farm/*/src 2>/dev/null)" ]'

# ---- CLEAN: what a project's builds leave in $WORK ----
sed "s/^CLEAN=.*/CLEAN='native out\/obj* ..\/..\/x \/etc link'/" "$T/keep" > .codefo/config
mk='mkdir -p "$WORK/native" "$WORK/out/obj1" "$WORK/out/keep"; echo b > "$WORK/native/b"; echo r > "$WORK/result"; mkdir -p "$HOME/precious"; echo p > "$HOME/precious/p"; ln -s "$HOME/precious" "$WORK/link"'
out=$("$CFO" farm -- "$mk" 2>/dev/null); id=$(printf '%s\n' "$out" | sed -n 's/^farm \([^ ]*\) .*/\1/p'); F="$S/farm/$id"
check "the paths of CLEAN go when the run ends; results and logs stay" '[ ! -e "$F/work/native" ] && [ ! -e "$F/work/out/obj1" ] && [ -d "$F/work/out/keep" ] && [ -f "$F/work/result" ] && [ -f "$F/run.log" ]'
check "no link is followed, and nothing outside is touched" '[ -L "$F/work/link" ] && [ -f "$HOME/precious/p" ]'
old="$S/farm/20200101-000000-1"; mkdir -p "$old/work/native" "$old/src" "$S/farm/20200101-000000-2/work"; echo b > "$old/work/native/b"; echo l > "$old/run.log"; ln -s "$HOME/precious" "$S/farm/20200101-000000-2/work/native"
aged() { find "$S/farm" -maxdepth 1 -name "20200101*" -exec touch -t "$1" {} +; }
aged 202001010000; "$CFO" farm -- true >/dev/null 2>&1
check "runs of an older CodeFO are not cleaned by themselves" '[ -d "$old/src" ] && [ -d "$old/work/native" ]'
( cd "$old/work/native" && exec sleep 60 ) & live=$!; sleep 1
if [ -d /proc/self ] || command -v lsof >/dev/null; then check "nor shown by tidy while a process works in them" '! "$CFO" tidy 2>/dev/null | grep -q "20200101-000000-1/"'; fi
kill $live; wait $live 2>/dev/null
out=$("$CFO" tidy 2>/dev/null)
check "tidy shows each thing, and removes nothing" 'printf "%s" "$out" | grep -q "farm/20200101-000000-1/work/native" && printf "%s" "$out" | grep -q "farm/20200101-000000-1/src" && [ -d "$old/src" ]'
check "tidy says how many there are over 14 days" 'printf "%s" "$out" | grep -q "2 farm run(s) over 14 days old"'
aged "$(date -v-3H +%Y%m%d%H%M 2>/dev/null || date -d '3 hours ago' +%Y%m%d%H%M)"; "$CFO" tidy --yes >/dev/null 2>&1
check "with --yes the builds of recent ones go, and their logs stay" '[ ! -e "$old/src" ] && [ ! -e "$old/work/native" ] && [ -f "$old/run.log" ] && [ -f "$HOME/precious/p" ] && [ -L "$S/farm/20200101-000000-2/work/native" ]'
cp "$T/keep" .codefo/config

# ---- the build cache ----
out=$("$CFO" farm -- 'echo "$CFO_BUILD_CACHE"; echo o > "$CFO_BUILD_CACHE/.t"; mv "$CFO_BUILD_CACHE/.t" "$CFO_BUILD_CACHE/o"')
check "a farm run has the project's build cache" 'printf "%s" "$out" | grep -qx "$S/build-cache"'
check "and finds there what the last one left" '"$CFO" farm -- "cat \$CFO_BUILD_CACHE/o" | grep -qx o'
for i in 1 2 3 4; do dd if=/dev/zero of="$S/build-cache/f$i" bs=1024 count=400 2>/dev/null; touch -t 20200101000$i "$S/build-cache/f$i"; done
CFO_BUILD_CACHE_MB=1 "$CFO" farm -- true >/dev/null
check "over its limit the oldest go, down to it" '[ ! -e "$S/build-cache/f1" ] && [ ! -e "$S/build-cache/f2" ] && [ -f "$S/build-cache/f4" ] && [ -f "$S/build-cache/o" ] && [ "$(du -sk "$S/build-cache" | cut -f1)" -le 1024 ]'
check "0 turns it off" 'CFO_BUILD_CACHE_MB=0 "$CFO" farm -- "echo cache=\$CFO_BUILD_CACHE" | grep -qx "cache="'
printf '#!/bin/sh\necho "ccache $CCACHE_DIR $CCACHE_MAXSIZE $CCACHE_BASEDIR"\n' > "$T/bin/ccache"; chmod +x "$T/bin/ccache"; [ -e "$T/bin/cc" ] || ln -s ccache "$T/bin/cc"
check "ccache, where it is installed, keeps its half there" '"$CFO" farm -- "cc" | grep -qx "ccache $S/build-cache/ccache 2560M $S"'
rm "$T/bin/ccache"; check "and is left alone where it is not" '"$CFO" farm -- "echo dir=\$CCACHE_DIR" | grep -qx "dir="'
# Two jobs at once write the same entry aside and rename it: nobody reads half of one.
w='for i in $(seq 40); do if [ -f "$CFO_BUILD_CACHE/big" ]; then [ "$(wc -c < "$CFO_BUILD_CACHE/big" | tr -d " ")" = 300000 ] || echo TORN; fi; t="$CFO_BUILD_CACHE/.big.$$"; head -c 300000 /dev/zero > "$t"; mv "$t" "$CFO_BUILD_CACHE/big"; done; echo done'
CFO_BUILD_CACHE_MB=1 "$CFO" farm -- "$w" > "$T/a" & CFO_BUILD_CACHE_MB=1 "$CFO" farm -- "$w" > "$T/b"; wait
check "two at once end well and break nothing" 'grep -qx done "$T/a" && grep -qx done "$T/b" && ! grep -q TORN "$T/a" "$T/b" && [ ! -e "$S/build-cache.lock" ]'

# ---- the cores ----
N=$(getconf _NPROCESSORS_ONLN)
see='echo "cores $JOBS $(nproc)"'; export see2="echo inner \$JOBS"
check "a job alone has them all, and nproc agrees with JOBS" '"$CFO" farm -- "$see" | grep -qx "cores $N $N"'
"$CFO" farm -- 'touch "$HOME/a"; while [ -f "$HOME/a" ]; do sleep 0.2; done' > "$T/a" & until [ -f "$HOME/a" ]; do sleep 0.2; done
check "two of the captain share them in halves" '"$CFO" farm -- "$see" | grep -qx "cores $((N / 2)) $((N / 2))"'
J="$CFO_HOME/server/setup/job.sh"; export J; out=$(CFO_ROOT="$HOME/codefo" CFO_PROJ="$S" CFO_PRIO=agent sh "$J" run "$see; sh \"\$J\" run \"\$see2\"; ps -o nice= -p \$\$ | tr -d ' '" 2>&1)
check "an agent's gets half of the captain's, and goes behind" 'c=$(printf "%s\n" "$out" | sed -n "s/^cores \([0-9]*\) .*/\1/p"); [ "$c" -le $(((N + 2) / 3)) ] && [ "$c" -ge $((N / 3)) ] && printf "%s\n" "$out" | grep -qxE "1[0-9]|20" && printf "%s\n" "$out" | grep -qx "inner $c"'
rm "$HOME/a"; wait; check "when all end nobody holds any" '[ -z "$(ls "$HOME/codefo/cpu" | grep "[0-9]")" ] && [ ! -e "$HOME/codefo/cpu/lock" ]'
echo 2 > "$HOME/codefo/cpu/999999"; check "one that was killed is forgotten" '"$CFO" farm -- "$see" | grep -qx "cores $N $N"'
CFO_ROOT="$HOME/codefo" CFO_PROJ="$S" sh "$CFO_HOME/server/setup/job.sh" run 'exit 7'; check "the exit code of the command is the job's" "[ $? = 7 ]"

# ---- what already passed ----
sed "s/^RESULT_CACHE=.*/RESULT_CACHE='farm gate'/" "$T/keep" > .codefo/config
c='echo ran >> "$HOME/count"; echo "all good"'; n() { wc -l < "$HOME/count" | tr -d ' '; }; : > "$HOME/count"
"$CFO" farm -- "$c" >/dev/null; out=$("$CFO" farm -- "$c")
check "the same tree and command run once, and it says so" '[ "$(n)" = 1 ] && printf "%s" "$out" | grep -q "cached: this same tree passed" && printf "%s" "$out" | grep -qx "all good" && printf "%s" "$out" | grep -q "exit 0"'
check "--fresh runs it" '"$CFO" farm --fresh -- "$c" >/dev/null; [ "$(n)" = 2 ]'
check "another command, or another environment, runs" '"$CFO" farm -- "$c; true" >/dev/null; [ "$(n)" = 3 ] && sed -i.b "s/^SETUP=.*/SETUP=\"export MODE=x\"/" .codefo/config && "$CFO" farm -- "$c" >/dev/null; [ "$(n)" = 4 ]'
git commit -q --allow-empty -m same; check "another commit with the same tree does not" '"$CFO" farm -- "$c" | grep -q cached: && [ "$(n)" = 4 ]'
echo z > z.txt; git add z.txt; git commit -qm z; check "another tree does" '"$CFO" farm -- "$c" >/dev/null; [ "$(n)" = 5 ]'
f='echo ran >> "$HOME/count"; exit 1'; "$CFO" farm -- "$f" >/dev/null; "$CFO" farm -- "$f" >"$T/o"; check "a failure is never kept" '[ "$(n)" = 7 ] && ! grep -q cached: "$T/o"'
check "a sweep always runs" '"$CFO" farm --sweep 2 -- "$c" >/dev/null; "$CFO" farm --sweep 2 -- "$c" >/dev/null; [ "$(n)" = 11 ]'
cp "$T/keep" .codefo/config; "$CFO" farm -- "$c" >/dev/null; "$CFO" farm -- "$c" >/dev/null; check "without RESULT_CACHE everything runs" '[ "$(n)" = 13 ]'
# The gate: only the tests are kept, the branch is looked at every time.
sed -e "s/^RESULT_CACHE=.*/RESULT_CACHE=gate/" -e "s/^TEST=.*/TEST='echo ran >> \"\$HOME\/count\"; echo 3 tests'/" "$T/keep" > .codefo/config; git stash list >/dev/null; git add -A; git commit -qm gatecfg
git checkout -q -b agent/g; "$CFO" gate >/dev/null 2>&1; k=$(n); out=$("$CFO" gate 2>&1)
check "the gate does not repeat the tests of a tree that passed" '[ "$(n)" = "$k" ] && printf "%s" "$out" | grep -q "cached:"'
check "but it looks at the branch" 'printf "%s" "$out" | grep -q "branch: agent/g"'
check "--fresh, and a tree with changes, run them" '"$CFO" gate --fresh >/dev/null 2>&1; [ "$(n)" = $((k + 1)) ] && echo more >> z.txt && "$CFO" gate >/dev/null 2>&1; [ "$(n)" = $((k + 2)) ]'
git checkout -q z.txt; git checkout -q main
# ---- the summary ----
cp "$T/keep" .codefo/config; job() { CFO_ROOT="$T/j" CFO_PROJ="$T/j" CFO_LOG="$T/j/log" CFO_LOG_NAME=L sh "$CFO_HOME/server/setup/job.sh" farm "$1"; }; mkdir "$T/j"
is() { printf '%s\n' "$2" > "$T/said"; job "cat '$T/said'; exit $4" > "$T/o"; check "summary of $1" "grep -q '^summary: .*, $3\$' '$T/o'"; }
is doctest '[doctest] test cases: 12 | 10 passed | 2 failed | 1 skipped' '10 passed, 2 failed' 1
is pytest 'FAILED tests/test_a.py::test_x - boom
==== 1 failed, 7 passed, 2 skipped in 0.52s ====' '7 passed, 1 failed' 1
check "with the name of each failure" 'grep -qx "  failed: tests/test_a.py::test_x" "$T/o"'
is unittest 'FAIL: test_b (m.C)
Ran 9 tests in 0.1s

FAILED (failures=1, errors=1, skipped=2)' '5 passed, 2 failed' 1
is ctest '97% tests passed, 1 tests failed out of 30
	  3 - parse_all (Failed)' '29 passed, 1 failed' 8
is cargo 'test result: ok. 3 passed; 0 failed; 0 ignored
test result: FAILED. 4 passed; 1 failed; 0 ignored
---- a::b stdout ----' '7 passed, 1 failed' 101
is vitest ' FAIL  src/a.test.ts > adds
      Tests  1 failed | 3 passed (4)' '3 passed, 1 failed' 1
is GoogleTest '[  PASSED  ] 5 tests.
[  FAILED  ] 1 test, listed below:
[  FAILED  ] A.b' '5 passed, 1 failed' 1
is "an unknown program" 'fine, I think' 'how many tests is unknown' 0
check "it never makes a number up" 'grep -q "^time: build unknown, build and run" "$T/o"'
job 'echo "3 passed, 0 failed"; printf "build 2\nrun 3\npassed 40\nfailed 1\nFAIL one name\n" >> "$CFO_SUMMARY"; exit 4' > "$T/o"
check "what the project says wins, and a failure is a failure" 'grep -qx "summary: FAIL (exit 4), 40 passed, 1 failed" "$T/o" && grep -qx "  failed: one name" "$T/o" && grep -q "^time: build 2 s, run 3 s, waited 0 s; [0-9]* cores" "$T/o" && grep -qx "log: L" "$T/o"'
job 'printf "Ran 3 tests in 1s\n\nOK\n" > l1; echo "4 passed, 0 failed" > l2; printf "read l1\nread l2\nbuild 1\n" >> "$CFO_SUMMARY"' > "$T/o"; rm -f l1 l2
check "logs that the project names are read" 'grep -qx "summary: PASS, 7 passed, 0 failed" "$T/o"'
git branch other main~3; "$CFO" farm --ref other -- 'sleep 2; git rev-parse HEAD' > "$T/a" & sleep 0.3; "$CFO" farm -- 'sleep 2; git rev-parse HEAD' > "$T/b"; wait
check "two runs at once test each its own code, and leave no branch" 'grep -qx "$(git rev-parse other)" "$T/a" && grep -qx "$(git rev-parse main)" "$T/b" && [ -z "$(git --git-dir="$S/origin.git" for-each-ref "refs/heads/cfo-farm*")" ]'
check "--lines gives more of the output" '[ "$("$CFO" farm --lines 40 -- "seq 100" | grep -cx "[0-9]*")" = 40 ] && [ "$("$CFO" farm -- "seq 100" | grep -cx "[0-9]*")" = 15 ]'
sed "s/^TEST=.*/TEST='seq 50; echo 8 passed, 0 failed'/" "$T/keep" > .codefo/config; git add -A; git commit -qm sum; git update-ref refs/remotes/origin/main main; git checkout -q -b agent/s; out=$("$CFO" gate --lines 5 2>&1); git checkout -q main
check "the gate has it too, and still ends with its verdict" 'printf "%s\n" "$out" | grep -qx "summary: PASS, 8 passed, 0 failed" && printf "%s\n" "$out" | grep -qx 47 && [ "$(printf "%s\n" "$out" | tail -1)" = "GATE: PASS" ]'
# ---- quick tests ----
printf '%s\n' 'sh -c "$CFO_TEST_QUICK" > "$HOME/quick" 2>&1; echo "$CFO_PROMPT" > "$HOME/prompt"; echo q > q.txt; git add q.txt; git commit -qm q; sh -c "$CFO_GATE" > "$HOME/gate" 2>&1; git push -q origin "agent/$CFO_TASK"; echo r > "$CFO_REPORT"' > "$HOME/quick.sh"
"$CFO" lane add quick --local --cmd "sh $HOME/quick.sh" --slots 3 >/dev/null
printf '# Task `quick`: x\n\nSize: small\n' > .codefo/tasks/quick.md; cp .codefo/tasks/quick.md .codefo/tasks/quick2.md
sed -e "s/^LANES=.*/LANES='quick'/" -e "s/^TEST_QUICK=.*/TEST_QUICK='echo only the quick'/" -e "s/^TEST=.*/TEST='echo the whole suite'/" "$T/keep" > .codefo/config; git add -A; git commit -qm quick
"$CFO" run quick >/dev/null; "$CFO" wait quick --poll 1 >/dev/null
check "the agent has the quick tests and is told so" 'grep -qx "only the quick" "$HOME/quick" && grep -q "CFO_TEST_QUICK" "$HOME/prompt"'
check "its gate runs the whole suite" 'grep -q "the whole suite" "$HOME/gate" && grep -q "GATE: PASS" "$HOME/gate"'
sed -i.b "s/^TEST_QUICK=.*/TEST_QUICK=''/" .codefo/config; rm .codefo/config.b; git add -A; git commit -qm noquick; "$CFO" run quick2 >/dev/null; "$CFO" wait quick2 --poll 1 >/dev/null
check "without TEST_QUICK the prompt says nothing" '! grep -q "CFO_TEST_QUICK" "$HOME/prompt"'
cp "$T/keep" .codefo/config

# ---- a disk that fills ----
rm "$T/bin/df"; printf '#!/bin/sh\necho "Filesystem 1024-blocks Used Available Capacity Mounted"; f=$(cat "%s/free"); echo "/dev/x 100 $((100 - f)) $f 1%% /"\n' "$T" > "$T/bin/df"; chmod +x "$T/bin/df"
echo 7 > "$T/free"
check "under 10% plan and doctor say so, and work goes on" '"$CFO" plan 2>&1 | grep -q "here has only 7% of its disk free" && "$CFO" doctor 2>&1 | grep -q "only 7% of its disk" && "$CFO" farm -- "echo ran" 2>/dev/null | grep -q ran'
echo 2 > "$T/free"
check "under 3% nothing new starts" '! "$CFO" farm -- "echo ran" >"$T/o" 2>&1 && grep -q "no room to start" "$T/o" && ! "$CFO" run slow --lane slow >"$T/o" 2>&1 && grep -q "no room to start" "$T/o" && [ ! -f "$HOME/codefo/running/web__slow" ]'
echo 50 > "$T/free"; check "with room there is no warning" '! "$CFO" plan 2>&1 | grep -q "disk"'

# ---- the gate on the captain's machine ----
mkdir build; echo mine > build/mine; mkdir sub
printf '%s\n' 'mkdir -p sub/__pycache__ node_modules "$WORK/cmake-3"; echo p > sub/__pycache__/p; echo n > node_modules/n; echo j > "$TMPDIR/j"; echo l > "$WORK/t.log"; exit 5' > gate-test.sh
sed "s/^GATE=.*/GATE='sh gate-test.sh'/" "$T/keep" > .codefo/config; "$CFO" gate; rc=$?
W="$CODEFO_CONFIG_DIR/gate/web"
check "cfo gate gives the gate's result" '[ $rc = 5 ]'
check "it removes the caches it made, not what was there, nor dependencies" '[ ! -e sub/__pycache__ ] && [ -f build/mine ] && [ -f node_modules/n ]'
check "its log stays, its builds and temporary files do not" '[ -f "$W/t.log" ] && [ ! -e "$W/cmake-3" ] && [ -z "$(ls "$TMPDIR")" ]'

# ---- cfo update ----
mkdir "$T/up"; cp -R "$CFO_HOME/bin" "$CFO_HOME/server" "$CFO_HOME/templates" "$CFO_HOME/skills" "$CFO_HOME/VERSION" "$T/up"
( cd "$T/up" && git init -q && git add -A && git commit -qm v1 ); git -C "$T/up" tag v1; git clone -q "$T/up" "$T/mine"; git clone -q --branch v1 "$T/up" "$T/rel" 2>/dev/null; old=$(cat "$T/mine/VERSION")
check "with nothing new it says so" '"$T/mine/bin/cfo" update | grep -q "no newer version"'
mkdir -p "$HOME/codefo/llm"; echo mine > "$HOME/codefo/llm/llm.conf"
( cd "$T/up" && echo 99.0.0 > VERSION && echo "# new" >> server/llm/status.sh && git commit -qam v2 )
echo x >> "$T/mine/VERSION"; check "it does not touch a copy with changes" '! "$T/mine/bin/cfo" update >/dev/null 2>&1 && [ "$(tail -1 "$T/mine/VERSION")" = x ]'
git -C "$T/mine" checkout -q VERSION; echo untracked > "$T/mine/note"; conf=$(cat "$CODEFO_CONFIG_DIR/servers/here.conf"); out=$("$T/mine/bin/cfo" update 2>&1)
check "it brings the new version" 'printf "%s" "$out" | grep -q "CodeFO $old -> 99.0.0" && [ "$("$T/mine/bin/cfo" version)" = 99.0.0 ]'
check "and the servers' scripts, never their settings or yours" 'tail -1 "$HOME/codefo/llm/status.sh" | grep -q "# new" && [ "$(cat "$HOME/codefo/llm/llm.conf")" = mine ] && [ "$(cat "$CODEFO_CONFIG_DIR/servers/here.conf")" = "$conf" ] && [ -f "$T/mine/note" ]'
check "a clone of a release, on no branch, updates too" '! git -C "$T/rel" symbolic-ref -q HEAD >/dev/null && "$T/rel/bin/cfo" update >/dev/null 2>&1 && [ "$("$T/rel/bin/cfo" version)" = 99.0.0 ]'
( cd "$T/up" && echo "# newer" >> templates/gate.sh && git commit -qam v3 ); cp "$CFO_HOME/templates/gate.sh" .codefo/gate.sh; "$T/mine/bin/cfo" update >/dev/null 2>&1
check "gate --update renews a gate that nobody changed" '"$T/mine/bin/cfo" gate --update >/dev/null && tail -1 .codefo/gate.sh | grep -qx "# newer"'
echo "# mine" >> .codefo/gate.sh; check "and leaves one with changes" '! "$T/mine/bin/cfo" gate --update >/dev/null 2>&1 && tail -1 .codefo/gate.sh | grep -qx "# mine"'
rm -rf "$T/mine/.git"; check "a copy that is not a clone gets the way out" '"$T/mine/bin/cfo" update 2>&1 | grep -q "git clone"'

echo "care tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
