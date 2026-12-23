#!/bin/sh
# What runs leave behind on a machine that runs agents or the farm. CodeFO copies this file there and runs it before and after every
# task and farm run:   sh sweep.sh ROOT PROJECT 0|1 [ENDED_TASK]     0 only measures, 1 removes; prints the KB
# Only things that a run made, and only when that run is over:
# - ROOT/tmp/<pid>: the temporary folder of a run
# - what git ignores in a task's worktree (node_modules, build, __pycache__...): the worktree is made new for each task
# - folders, and files over 1 MB that are not logs, in the task's scratch folder ($WORK)
# - farm/<id>/src, when the run was cut
# - the project's download cache (npm, pip, uv), when it is over CFO_CACHE_MB and nothing is running
# Branches, reports, logs and files that are not ignored are never touched.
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
  [ -d "$d" ] || continue
  if [ -f "$d/pid" ]; then if alive "$(cat "$d/pid")"; then busy=1; continue; fi
  else [ -n "$(find "$d" -maxdepth 0 -mtime +0)" ] || continue; fi   # a run of an older CodeFO, or one that starts now
  drop "$d/src"; for x in "$d"/work/cmake-*; do drop "$x"; done
done
if [ $busy = 0 ]; then
  for x in work/cmake-*; do drop "$x"; done   # older versions built there
  [ ! -d cache ] || [ "$(du -sk cache | cut -f1)" -le $((${CFO_CACHE_MB:-2048} * 1024)) ] || drop cache
fi
echo $kb
