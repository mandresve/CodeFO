#!/bin/sh
# Build the game and open it. The first time it downloads and builds raylib.
set -e
cd "$(dirname "$0")"
cmake -S . -B build-game -DGAME_WINDOW=ON -DCMAKE_BUILD_TYPE=Release > /dev/null
cmake --build build-game -j "${JOBS:-4}" --target program
exec ./build-game/@SLUG@
