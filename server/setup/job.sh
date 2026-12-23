#!/bin/sh
# What CodeFO puts around the builds and tests of a project, on the machine that runs them (a server, or the captain's own). CodeFO copies
# this file there. Variables: CFO_ROOT (CodeFO's folder), CFO_PROJ (the project's folder in it).
#   sh job.sh env      prints the exports of the build cache: CFO_BUILD_CACHE, and ccache's when it is installed
#   sh job.sh run CMD  runs it with its share of the cores: JOBS and nproc say how many. CFO_PRIO=agent goes behind the captain's
#   sh job.sh farm CMD | gate CMD   the same, for a farm run or a gate, with the summary at the end
#   sh job.sh test CMD   TEST inside the gate. In it and in a farm run, with RESULT_CACHE, what this same tree already
#                      passed is not run again (CFO_RESULTS: where; CFO_FRESH=1: run it)
set -u
case "$0" in /*) CFO_JOB_SH=$0; export CFO_JOB_SH ;; esac   # the gate of the project calls it for TEST
q() { printf "'%s'" "$(printf %s "$1" | sed "s/'/'\\\\''/g")"; }

# ---- the build cache: one folder per project for its farm runs, gates and agents. sweep.sh keeps it under CFO_BUILD_CACHE_MB, the
# oldest first. Many jobs use it at once: write aside in the same folder and rename (docs/FARM.md).
cache_env() {
  mb=${CFO_BUILD_CACHE_MB:-5120}; case "$mb" in ''|*[!0-9]*) mb=5120 ;; esac
  [ "$mb" -gt 0 ] || return 0
  c="$CFO_PROJ/build-cache"; mkdir -p "$c" 2>/dev/null && [ -w "$c" ] || return 0
  echo "export CFO_BUILD_CACHE=$(q "$c")"
  # ccache, only where somebody installed it and did not set it up in another way.
  [ -z "${CCACHE_DIR:-}${CCACHE_DISABLE:-}" ] && command -v ccache >/dev/null 2>&1 || return 0
  b="$CFO_ROOT/ccache-bin"; mkdir -p "$b" 2>/dev/null; cc=$(command -v ccache)
  for x in cc c++ gcc g++ clang clang++; do
    [ -L "$b/$x" ] || { command -v "$x" >/dev/null 2>&1 && ln -s "$cc" "$b/$x" 2>/dev/null; }; done
  # Each run has its own folder: paths inside the project's count as relative, so that the next run finds what this one compiled.
  echo "export CCACHE_DIR=$(q "$c/ccache") CCACHE_MAXSIZE=$((mb / 2))M CCACHE_BASEDIR=$(q "$CFO_PROJ") CCACHE_NOHASHDIR=1 PATH=$(q "$b"):\"\$PATH\""
}

# ---- the cores: a job alone has them all; several share them, and the captain's get twice an agent's. CFO_ROOT/cpu/<pid> holds the
# weight of each one at work. When one starts or ends, the others move too: taskset pins every process of each job. Without taskset
# (macOS) only JOBS and nproc say it.
CPU="$CFO_ROOT/cpu"
cpu_lock() { n=0; while ! mkdir "$CPU/lock" 2>/dev/null; do n=$((n + 1)); [ $n -lt 100 ] || { rmdir "$CPU/lock" 2>/dev/null; n=0; }; sleep 0.1; done; }
cpu_unlock() { rmdir "$CPU/lock" 2>/dev/null; }
cpu_live() {   # "pid weight" of each job at work; forgets the ones that died
  for f in "$CPU"/[0-9]*; do [ -f "$f" ] || continue; p=${f##*/}; if kill -0 "$p" 2>/dev/null; then echo "$p $(cat "$f")"; else rm -f "$f"; fi; done | sort -n
}
cpu_all() {   # the cores of this machine that jobs may use, one per line
  a=""; [ ! -r /proc/self/status ] || a=$(sed -n 's/^Cpus_allowed_list:[[:space:]]*//p' /proc/self/status)
  [ -n "$a" ] || a="0-$(($(getconf _NPROCESSORS_ONLN) - 1))"
  printf '%s\n' "$a" | tr ',' '\n' | awk -F - '{ for (i = $1; i <= ($2 == "" ? $1 : $2); i++) print i }'
}
cpu_share() {   # "pid count list" for each job, in the order of cpu_live
  cpu_live | awk -v cores="$(tr '\n' ' ' < "$CPU/all")" 'BEGIN { n = split(cores, c, " ") } { p[NR] = $1; w[NR] = $2; W += $2 }
    END { for (i = 1; i <= NR; i++) { a = int(n * s / W + 0.5); s += w[i]; b = int(n * s / W + 0.5); if (b <= a) { a = (i - 1) % n; b = a + 1 }
      l = c[a + 1]; for (k = a + 2; k <= b; k++) l = l "," c[k]; print p[i], b - a, l } }'
}
cpu_pin() {   # each job, with all its processes, on its cores
  command -v taskset >/dev/null 2>&1 || return 0
  cpu_share | while read -r p n l; do
    ps -Ao pid=,ppid= | awk -v r="$p" '{ up[$1] = $2 } END { for (x in up) { y = x; for (i = 0; i < 64 && y > 1 && y != r; i++) y = up[y]; if (y == r) print x } }' |
      while read -r x; do taskset -acp "$l" "$x" >/dev/null 2>&1; done; done
}
cpu_join() {   # sets CORES and WAITED. The first of a tree of jobs counts; what runs inside it shares its cores
  CORES=${JOBS:-$(getconf _NPROCESSORS_ONLN)}; WAITED=0
  [ -z "${CFO_JOB:-}" ] || return 0
  CFO_JOB=$$; export CFO_JOB
  CORES=$(getconf _NPROCESSORS_ONLN)
  mkdir -p "$CPU" 2>/dev/null && [ -w "$CPU" ] || return 0   # an agent in a sandbox: no share, as before
  weight=2; [ "${CFO_PRIO:-}" != agent ] || weight=1
  max=${CFO_MAX_JOBS:-$((CORES / 4))}; [ "$max" -ge 2 ] || max=2; t0=$(date +%s)
  while :; do   # too many at once would only slow each other: an agent waits, up to 15 minutes; the captain never does
    cpu_lock; [ -n "$(cpu_live)" ] || cpu_all > "$CPU/all"
    WAITED=$(($(date +%s) - t0))
    [ $weight = 1 ] && [ "$(cpu_live | wc -l)" -ge "$max" ] && [ $WAITED -lt 900 ] || break
    cpu_unlock; sleep 2; done
  trap cpu_leave EXIT; trap 'exit 143' HUP INT TERM
  echo $weight > "$CPU/$$"; cpu_pin; cpu_pin   # twice: a process may have been starting others
  CORES=$(cpu_share | sed -n "s/^$$ \([0-9]*\) .*/\1/p"); cpu_unlock
  if ! command -v taskset >/dev/null 2>&1; then
    mkdir -p "$TMPDIR/cfo-bin.$$" && printf '#!/bin/sh\necho "$JOBS"\n' > "$TMPDIR/cfo-bin.$$/nproc" && chmod +x "$TMPDIR/cfo-bin.$$/nproc" && PATH="$TMPDIR/cfo-bin.$$:$PATH"; fi
}
cpu_leave() { rm -rf "$TMPDIR/cfo-bin.$$"; cpu_lock; rm -f "$CPU/$$"; cpu_pin; cpu_unlock; }
start() {   # start CMD — with its cores, behind the captain's when it is an agent's
  JOBS=${CFO_JOBS:-$CORES}; export JOBS PATH
  if [ "${CFO_PRIO:-}" = agent ]; then nice -n 10 sh -c "$1"; else sh -c "$1"; fi
}

# ---- results: what passed is kept in CFO_PROJ/results/<key>/log. A failure never is. The key is everything that may change the result: the
# git tree (all of it saved), the command, the variables, the system and the versions of the tools. In doubt it runs.
sum() { if command -v sha256sum >/dev/null 2>&1; then sha256sum; else shasum -a 256; fi | cut -d' ' -f1; }
result_key() {   # result_key farm|gate CMD — nothing when the result cannot be kept
  case " ${CFO_RESULTS:-} " in *" $1 "*) ;; *) return 1 ;; esac
  tree=$(git rev-parse -q --verify 'HEAD^{tree}') && dirty=$(git status --porcelain 2>/dev/null) && [ -z "$dirty" ] || return 1
  { echo "1 $1 $tree"; printf '%s\n' "$2"; uname -srm; cat /etc/os-release 2>/dev/null; ls -ldn /usr/lib /usr/lib64 /usr/local/lib 2>/dev/null
    env | grep -vE '^(CFO_[A-Z_]*|CODEFO_[A-Z_]*|ID|REF|FROM|TO|J|CMD|ALIAS|PROJECT|WORK|JOBS|TMPDIR|PWD|OLDPWD|SHLVL|_|SSH_[A-Z_]*|XDG_SESSION_[A-Z]*|GIT_(AUTHOR|COMMITTER)_[A-Z]*)=' | sed "s|$TMPDIR/cfo-bin[.0-9]*:||g" | LC_ALL=C sort
    for t in cc c++ ld make cmake ninja rustc cargo node npm python3 java dotnet ruby swift; do command -v "$t" && "$t" --version 2>&1 | head -n 2; done </dev/null
    if command -v go; then go version; fi; } | sum
}
with_results() {   # with_results farm|gate CMD — run it, or print what it printed when it passed. Sets CACHED to when that was
  CACHED=""; key=$(result_key "$1" "$2") || key=""; r="$CFO_PROJ/results"
  if [ -n "$key" ] && [ "${CFO_FRESH:-0}" != 1 ] && [ -f "$r/$key/log" ]; then
    CACHED=$(cat "$r/$key/when"); cat "$r/$key/log"; touch "$r/$key"
    [ -z "${CFO_SUMMARY:-}" ] || cat "$r/$key/summary" >> "$CFO_SUMMARY" 2>/dev/null
    echo "cached: this same tree passed this command on $CACHED. Nothing was run (--fresh runs it)"; return 0; fi
  cpu_join
  [ -n "$key" ] && mkdir -p "$r/.$$" 2>/dev/null && [ -w "$r/.$$" ] || { start "$2"; return; }
  # Through a file and not a pipe, so that the exit code is the command's.
  start "$2" > "$r/.$$/log" 2>&1; code=$?
  cat "$r/.$$/log"
  read_logs
  if [ $code = 0 ] && [ "$(git rev-parse 'HEAD^{tree}')" = "$tree_was" ]; then
    tail -c 1000000 "$r/.$$/log" > "$r/.$$/l" && mv "$r/.$$/l" "$r/.$$/log"; date '+%Y-%m-%d %H:%M' > "$r/.$$/when"
    [ -z "${CFO_SUMMARY:-}" ] || grep -vE '^(build|run) ' "$CFO_SUMMARY" > "$r/.$$/summary"
    rm -rf "${r:?}/$key"; mv "$r/.$$" "$r/$key" 2>/dev/null; fi
  rm -rf "$r/.$$"; return $code
}

# ---- the summary: always the same lines at the end. What the project says in the file $CFO_SUMMARY wins ("passed N", "failed N", "build SECONDS",
# "run SECONDS", "FAIL name", "read LOG", a line each; the numbers of several lines add up); otherwise it is read from the log. What cannot be known is said so.
tally() {   # tally LOG — "passed N", "failed N" and "FAIL name", from what the usual test programs print
  LC_ALL=C sed 's/'"$(printf '\033')"'\[[0-9;]*[A-Za-z]//g' "$1" | LC_ALL=C awk '
    function num(re,  x) { if (!match($0, re)) return 0; x = substr($0, RSTART, RLENGTH); gsub(/[^0-9]/, "", x); return x + 0 }
    function add(p, f) { P += p; F += f; known = 1 }
    function name(x) { sub(/^[ \t]+/, "", x); sub(/[ \t]+$/, "", x); if (x != "" && !(x in seen)) { seen[x] = 1; names[++n] = x } }
    /test cases: *[0-9]+ *\|/ { add(num("[0-9]+ passed"), num("[0-9]+ failed")); next }                       # doctest, Catch2
    /^All tests passed \(.* in [0-9]+ test case/ { add(num("in [0-9]+ test"), 0); next }
    /^TEST CASE:/ { x = $0; sub(/^TEST CASE: */, "", x); name(x); next }
    /^\[  PASSED  \] [0-9]+ test/ { add(num("[0-9]+ test"), 0); next }                                        # GoogleTest
    /^\[  FAILED  \] [0-9]+ test/ { add(0, num("[0-9]+ test")); next }
    /^\[  FAILED  \] / { x = $0; sub(/^\[  FAILED  \] /, "", x); sub(/ \([0-9]+ ms\)$/, "", x); name(x); next }
    /tests passed, [0-9]+ tests failed out of [0-9]+/ { f = num("[0-9]+ tests failed"); add(num("out of [0-9]+") - f, f); next }   # CTest
    /^[ \t]*[0-9]+ - .* \((Failed|Timeout|SEGFAULT|Subprocess aborted|Not Run|Exit code .*)\)/ { x = $0; sub(/^[ \t]*[0-9]+ - /, "", x); name(x); next }
    /^test result: / { add(num("[0-9]+ passed"), num("[0-9]+ failed")); next }                               # Cargo
    /^---- .* stdout ----$/ { x = $0; sub(/^---- /, "", x); sub(/ stdout ----$/, "", x); name(x); next }
    /^Ran [0-9]+ tests? in / { ran = num("Ran [0-9]+"); next }                                               # unittest
    ran != "" && /^OK/ { add(ran - num("skipped=[0-9]+"), 0); ran = ""; next }
    ran != "" && /^FAILED \(/ { f = num("failures=[0-9]+") + num("errors=[0-9]+"); add(ran - f - num("skipped=[0-9]+"), f); ran = ""; next }
    /^(FAIL|ERROR): / { x = $0; sub(/^[A-Z]+: /, "", x); name(x); next }
    /^FAILED .*::/ { x = $0; sub(/^FAILED /, "", x); sub(/ - .*/, "", x); name(x); next }                    # pytest
    /([0-9]+ (passed|failed|errors?|skipped|deselected|warnings?|xfailed|xpassed)(, )?)+ in [0-9.]+s/ { add(num("[0-9]+ passed"), num("[0-9]+ failed") + num("[0-9]+ error")); next }
    /^ *Tests:? +.*[0-9]+ (passed|failed)/ { add(num("[0-9]+ passed"), num("[0-9]+ failed")); next }         # Vitest, Jest
    /^ *FAIL +.* > / { x = $0; sub(/^ *FAIL +/, "", x); name(x); next }
    /^(Passed|Failed)! +- Failed: / { add(num("Passed: +[0-9]+"), num("Failed: +[0-9]+")); next }             # dotnet
    /^# pass [0-9]+$/ { add($3, 0); next } /^# fail [0-9]+$/ { add(0, $3); next }                            # node --test
    /^not ok [0-9]+ - / { x = $0; sub(/^not ok [0-9]+ - /, "", x); name(x); next }
    /^ *--- FAIL: / { x = $3; name(x); add(0, 1); next } /^ *--- PASS: / { add(1, 0); next }                 # Go
    /[0-9]+ passed, [0-9]+ failed/ { add(num("[0-9]+ passed"), num("[0-9]+ failed")) }
    END { if (known) { print "passed " (P + 0); print "failed " (F + 0) } for (i = 1; i <= n; i++) print "FAIL " names[i] }'
}
read_logs() {   # "read FILE" in $CFO_SUMMARY: take the numbers and the names from that log
  [ -s "${CFO_SUMMARY:-}" ] && grep -q '^read ' "$CFO_SUMMARY" || return 0
  sed -n 's/^read //p' "$CFO_SUMMARY" | while IFS= read -r x; do [ ! -f "$x" ] || tally "$x"; done > "$CFO_SUMMARY.read"
  { grep -v '^read ' "$CFO_SUMMARY"; cat "$CFO_SUMMARY.read"; } > "$CFO_SUMMARY.new"; mv "$CFO_SUMMARY.new" "$CFO_SUMMARY"; rm -f "$CFO_SUMMARY.read"
}
summary() {   # summary LOG EXIT_CODE SECONDS LOG_NAME
  f="$TMPDIR/tally.$$"; read_logs; cp "$CFO_SUMMARY" "$f" 2>/dev/null || : > "$f"
  grep -qE '^(passed|failed) ' "$f" || { [ ! -f "$1" ] || tally "$1" >> "$f"; }
  when=$(sed -n 's/^cached //p' "$f" | tail -n 1)
  awk -v code="$2" -v total="$3" -v waited="$WAITED" -v cores="${CFO_JOBS:-$CORES}" -v cached="${CACHED:-$when}" -v log_name="$4" '
    $1 == "passed" { P += $2; known = 1 } $1 == "failed" { F += $2; known = 1 }
    $1 == "build" { B += $2; b = 1 } $1 == "run" { R += $2; r = 1 }
    $1 == "FAIL" { x = $0; sub(/^FAIL /, "", x); if (!(x in seen)) { seen[x] = 1; names[++n] = x } }
    END {
      printf "summary: %s%s, %s\n", (code ? "FAIL (exit " code ")" : "PASS"), (cached != "" ? " (cached, passed on " cached ")" : ""), (known ? (P + 0) " passed, " (F + 0) " failed" : "how many tests is unknown")
      if (code) { for (i = 1; i <= n && i <= 20; i++) print "  failed: " names[i]
        if (n > 20) print "  ... and " (n - 20) " more, in the log"; if (!n) print (known && !F ? "  failed: something else than a test; see the output" : "  failed: no test name in the log") }
      left = total - B; if (left < 0) left = 0
      if (cached != "") printf "time: nothing was run\n"
      else if (b) printf "time: build %d s, run %d s, waited %d s; %s cores\n", B + 0.5, (r ? R : left) + 0.5, waited, cores
      else printf "time: build unknown, build and run %d s, waited %d s; %s cores\n", total, waited, cores
      print "log: " log_name }' "$f"
  rm -f "$f"
}

TMPDIR=${TMPDIR:-/tmp}
CACHED=""; CORES=${JOBS:-$(getconf _NPROCESSORS_ONLN)}; WAITED=0
case "${1:-}" in
  env) cache_env ;;
  run) cpu_join; start "$2" ;;
  farm)   # everything the command prints goes to CFO_LOG; here, its last lines and the summary
    CFO_SUMMARY="$TMPDIR/summary.$$"; export CFO_SUMMARY; : > "$CFO_SUMMARY"
    t0=$(date +%s); tree_was=$(git rev-parse 'HEAD^{tree}' 2>/dev/null); with_results farm "$2" > "$CFO_LOG" 2>&1; code=$?; t=$(($(date +%s) - t0))
    tail -n "${CFO_LINES:-15}" "$CFO_LOG"; echo "exit $code, $t s (log: $CFO_LOG_NAME)"
    summary "$CFO_LOG" $code $((t - WAITED)) "$CFO_LOG_NAME"; rm -f "$CFO_SUMMARY"; exit $code ;;
  gate)   # the project's gate as it is, then the summary; "GATE: PASS" or "GATE: FAIL" is still the last line
    CFO_SUMMARY="$TMPDIR/summary.$$"; export CFO_SUMMARY; : > "$CFO_SUMMARY"; out="$TMPDIR/gate.$$"; log="${WORK:-$TMPDIR}/gate-test.log"; rm -f "$log"
    cpu_join; t0=$(date +%s); { start "$2"; echo $? > "$out.code"; } 2>&1 | tee "$out"; code=$(cat "$out.code"); t=$(($(date +%s) - t0))
    [ -z "${CFO_LINES:-}" ] || [ ! -f "$log" ] || { echo "--- the last $CFO_LINES lines of the tests"; tail -n "$CFO_LINES" "$log"; }
    [ -f "$log" ] || log="$out"
    if [ "$log" = "$out" ]; then n="(what is above)"; else n=$log; fi
    summary "$log" "$code" "$t" "$n"; tail -n 1 "$out" | grep '^GATE: '; rm -f "$out" "$out.code" "$CFO_SUMMARY"; exit "$code" ;;
  test)
    tree_was=$(git rev-parse 'HEAD^{tree}' 2>/dev/null); with_results gate "$2"; code=$?
    [ -z "$CACHED" ] || [ -z "${CFO_SUMMARY:-}" ] || echo "cached $CACHED" >> "$CFO_SUMMARY"; exit $code ;;
  *) echo "usage: job.sh env | run CMD | farm CMD | gate CMD | test CMD" >&2; exit 2 ;;
esac
