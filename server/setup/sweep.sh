#!/bin/sh
# What runs leave behind on a machine that runs agents or the farm. CodeFO copies this file there and runs it before and after every
# task and farm run:   sh sweep.sh ROOT PROJECT 0|1|2 [ENDED_TASK]
# 0 only measures, with what 2 would remove; 1 removes by itself; 2 also in farm runs made before CodeFO marked them (cfo tidy --yes,
# after showing them). Prints "KB<tab>path" for each thing in a farm run, then the total KB in the last line.
# Only things that a run made, and only when that run is over:
# - ROOT/tmp/<pid>: the temporary folder of a run
# - what git ignores in a task's worktree (node_modules, build, __pycache__...): the worktree is made new for each task
# - folders, and files over 1 MB that are not logs, in the task's scratch folder ($WORK)
# - in farm/<id>: src, when the run was cut, and in its $WORK cmake-* and the paths of CLEAN (.codefo/config, in CFO_CLEAN here)
# - the project's download cache (npm, pip, uv), when it is over CFO_CACHE_MB and nothing is running
# - the oldest files of the project's build cache, when it is over CFO_BUILD_CACHE_MB
# A run with a live process is left alone, whoever started it, and no symbolic link is followed. Branches, reports, logs and files that are not ignored are never touched.
set -u
root=$1; name=$2; do=$3; ended=${4:-}; kb=0
cd "$root" 2>/dev/null || { echo 0; exit 0; }
root=$(pwd)
alive() { case "$1" in ''|*[!0-9]*) return 1 ;; esac; kill -0 "$1" 2>/dev/null; }
drop() {
  [ -e "$1" ] && [ ! -L "$1" ] || return 0
  kb=$((kb + $(du -sk "$1" 2>/dev/null | tail -n 1 | cut -f1)))
  [ "$do" = 0 ] || rm -rf "$1" 2>/dev/null || { chmod -R u+w "$1"; rm -rf "$1"; }
}
for d in tmp/*; do [ -d "$d" ] || continue; alive "${d#tmp/}" || drop "$d"; done
# What every live process is using: its folder, its program and its arguments. One look for all the runs.
procs=$( { ps -Ao args= 2>/dev/null
  if [ -d /proc/self ]; then for x in /proc/[0-9]*/cwd /proc/[0-9]*/exe; do readlink "$x"; done 2>/dev/null
  elif command -v lsof >/dev/null 2>&1; then lsof -a -d cwd -Fn -u "$(id -u)" 2>/dev/null; fi; } | grep -F "/projects/$name/farm/")
in_use() { case "$procs" in *"/projects/$name/$1"[!0-9]*|*"/projects/$name/$1") return 0 ;; esac; return 1; }
inside() {   # inside BASE PATH — a real path below BASE, with no link on the way
  x=$1; rest=$2
  while [ -n "$rest" ]; do x="$x/${rest%%/*}"; [ ! -L "$x" ] || return 1; case "$rest" in */*) rest=${rest#*/} ;; *) rest="" ;; esac; done
  [ -e "$x" ]
}
cleans="cmake-*"
set -f; for c in ${CFO_CLEAN:-}; do case "$c" in /*|-*|.|./*|*..*|*[!A-Za-z0-9._/*?-]*) echo "sweep.sh: CLEAN: '$c' is not a path inside \$WORK: skipped" >&2 ;; *) cleans="$cleans ${c%/}" ;; esac; done; set +f
clean_run() {   # clean_run farm/ID
  for x in "$1/src"; do take "$1" "$x"; done
  [ -d "$1/work" ] && [ ! -L "$1/work" ] || return 0
  for c in $cleans_run; do take "$1" "$c"; done
}
take() { [ -e "$2" ] && inside "$1" "${2#"$1"/}" || return 0; b=$kb; drop "$2"; [ "$do" = 1 ] || printf '%s\t%s\n' $((kb - b)) "$2"; }
cd "projects/$name" 2>/dev/null || { echo $kb; exit 0; }
busy=0
running() {   # running TASK — is its agent still at work?
  [ "$1" != "$ended" ] && [ -f "$root/running/${name}__$1" ] || return 1
  alive "$(cut -d' ' -f2 "$root/running/${name}__$1")"
}
for f in "$root/running/${name}__"*; do [ ! -f "$f" ] || ! running "${f##*/"${name}__"}" || busy=1; done
for d in tasks/*; do
  [ -e "$d/.git" ] && [ ! -L "$d" ] || continue
  ! running "${d#tasks/}" || continue
  # The count is of what git would remove, in its own list.
  k=$(cd "$d" && [ -n "$(git ls-files -o -i --exclude-standard --directory 2>/dev/null | head -n 1)" ] &&
    git ls-files -z -o -i --exclude-standard --directory | xargs -0 du -sk 2>/dev/null | awk '{ s += $1 } END { print s + 0 }')
  [ -n "$k" ] || continue
  kb=$((kb + k)); [ "$do" = 0 ] || ( cd "$d" && git clean -ffdXq ) 2>/dev/null
done
for d in scratch/*; do
  [ -d "$d" ] && ! running "${d#scratch/}" || continue
  for x in "$d"/* "$d"/.[!.]*; do
    if [ -d "$x" ] || { [ "${x%.log}" = "$x" ] && [ -n "$(find "$x" -size +2048 2>/dev/null)" ]; }; then drop "$x"; fi; done
done
for d in farm/*; do
  [ -d "$d" ] && [ ! -L "$d" ] || continue
  if [ -f "$d/pid" ]; then if alive "$(cat "$d/pid")"; then busy=1; continue; fi
  else [ "$do" != 1 ] && [ -n "$(find "$d" -maxdepth 0 -mmin +60)" ] || continue; fi   # of an older CodeFO: only after showing it
  ! in_use "$d" || continue
  set -f; cleans_run=""; for c in $cleans; do cleans_run="$cleans_run $d/work/$c"; done; set +f
  clean_run "$d"
done
if [ $busy = 0 ]; then
  for x in work/cmake-*; do drop "$x"; done   # older versions built there
  [ ! -d cache ] || [ "$(du -sk cache | cut -f1)" -le $((${CFO_CACHE_MB:-2048} * 1024)) ] || drop cache
fi
prune() {   # keep build-cache under its limit: the oldest files go, down to 90%. ccache keeps its own half
  limit=$((${CFO_BUILD_CACHE_MB:-5120} * 1024)); own=0; [ ! -d build-cache/ccache ] || own=$(du -sk build-cache/ccache | cut -f1)
  if stat -c %Y . >/dev/null 2>&1; then set -- -c '%Y %b %n'; else set -- -f '%m %b %N'; fi
  find build-cache -path build-cache/ccache -prune -o -type f -exec stat "$@" {} + 2>/dev/null | sort -n > "$list"
  awk -v max=$((limit - own)) '{ s += $2 / 2; b[NR] = $2 / 2; sub(/^[0-9]+ [0-9]+ /, ""); f[NR] = $0 }
    END { if (s > max) for (i = 1; i <= NR && s > max * 0.9; i++) { print f[i]; s -= b[i] } }' "$list" | while read -r x; do rm -f "$x"; done
  find build-cache -mindepth 1 -path build-cache/ccache -prune -o -type d -empty -mmin +60 -exec rmdir {} + 2>/dev/null
}
# Results that nobody asked for in two weeks (job.sh). They are small: a log each.
if [ "$do" != 0 ] && [ -d results ] && [ ! -L results ]; then find results -mindepth 1 -maxdepth 1 -type d -mtime +14 -exec rm -rf {} +; fi
if [ "$do" != 0 ] && [ -d build-cache ] && [ ! -L build-cache ]; then
  [ -z "$(find build-cache.lock -maxdepth 0 -mmin +10 2>/dev/null)" ] || rmdir build-cache.lock
  if mkdir build-cache.lock 2>/dev/null; then list="build-cache.lock.list"; prune; rm -f "$list"; rmdir build-cache.lock; fi
fi
echo $kb
