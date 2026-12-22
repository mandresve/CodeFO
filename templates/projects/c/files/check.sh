#!/bin/sh
set -e
cd "$(dirname "$0")"
cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug -DSANITIZE=ON > /dev/null
cmake --build build -j "${JOBS:-4}"
cd build && ctest --output-on-failure "$@"
