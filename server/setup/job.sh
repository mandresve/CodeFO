#!/bin/sh
# What CodeFO puts around the builds and tests of a project, on the machine that runs them (a server, or the captain's own). CodeFO copies
# this file there. Variables: CFO_ROOT (CodeFO's folder), CFO_PROJ (the project's folder in it).
#   sh job.sh env      prints the exports of the build cache: CFO_BUILD_CACHE, and ccache's when it is installed
#   sh job.sh run CMD  runs it with its share of the cores: JOBS and nproc say how many. CFO_PRIO=agent goes behind the captain's
#   sh job.sh farm CMD | test CMD   the same, for a farm run or for TEST inside the gate; with RESULT_CACHE, what this same tree already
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
    echo "cached: this same tree passed this command on $CACHED. Nothing was run (--fresh runs it)"; return 0; fi
  cpu_join
  [ -n "$key" ] && mkdir -p "$r/.$$" 2>/dev/null && [ -w "$r/.$$" ] || { start "$2"; return; }
  # Through a file and not a pipe, so that the exit code is the command's.
  start "$2" > "$r/.$$/log" 2>&1; code=$?
  cat "$r/.$$/log"
  if [ $code = 0 ] && [ "$(git rev-parse 'HEAD^{tree}')" = "$tree_was" ]; then
    tail -c 1000000 "$r/.$$/log" > "$r/.$$/l" && mv "$r/.$$/l" "$r/.$$/log"; date '+%Y-%m-%d %H:%M' > "$r/.$$/when"
    rm -rf "${r:?}/$key"; mv "$r/.$$" "$r/$key" 2>/dev/null; fi
  rm -rf "$r/.$$"; return $code
}

TMPDIR=${TMPDIR:-/tmp}
case "${1:-}" in
  env) cache_env ;;
  run) cpu_join; start "$2" ;;
  farm) tree_was=$(git rev-parse 'HEAD^{tree}' 2>/dev/null); with_results farm "$2" ;;
  test) tree_was=$(git rev-parse 'HEAD^{tree}' 2>/dev/null); with_results gate "$2" ;;
  *) echo "usage: job.sh env | run CMD | farm CMD | test CMD" >&2; exit 2 ;;
esac
