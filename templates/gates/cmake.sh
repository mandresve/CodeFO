#!/bin/sh
# CodeFO gate for CMake: configure, build in parallel, ctest. The build folder is outside the project and is used again, so the
# next run only builds what changed. Options for the configuration: CMAKE_ARGS='-DX=ON'. No tests at all is a failure.
set -e
b="${WORK:-${TMPDIR:-/tmp}}/cmake-$(pwd -P | cksum | cut -d' ' -f1)"
t=$(date +%s)
# shellcheck disable=SC2086
cmake -S . -B "$b" -DCMAKE_BUILD_TYPE=Debug -DBUILD_TESTING=ON ${CMAKE_ARGS:-} >/dev/null
cmake --build "$b" -j "${JOBS:-2}"
[ -z "${CFO_SUMMARY:-}" ] || echo "build $(($(date +%s) - t))" >> "$CFO_SUMMARY"
cd "$b" && ctest --output-on-failure --no-tests=error -j "${JOBS:-2}"
