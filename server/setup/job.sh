#!/bin/sh
# What CodeFO puts around the builds and tests of a project, on the machine that runs them (a server, or the captain's own). CodeFO copies
# this file there. Variables: CFO_ROOT (CodeFO's folder), CFO_PROJ (the project's folder in it).
#   sh job.sh env      prints the exports of the build cache: CFO_BUILD_CACHE, and ccache's when it is installed
set -u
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

case "${1:-}" in
  env) cache_env ;;
  *) echo "usage: job.sh env" >&2; exit 2 ;;
esac
