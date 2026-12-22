# Task `tpl-cpp`: a project template for C++ programs

Size: medium
Kind: code

**Context budget:** read `docs/TEMPLATES.md`, then every file under `templates/projects/cli/` (about 270 lines), once each. Do not read
`bin/cfo` nor `tests/`. The pattern to copy is `templates/projects/cli/`: same files, same style, same level of detail.

**Data that is the same in every template.** Files say `@NAME@` (the project), `@SLUG@` (the same in small letters with `-`), `@ITEM@` (one
word, the thing it keeps). `@ABOUT@` only in `README.md`. Never write a plural of `@ITEM@`. `QUESTIONS` is the line of `cli`, unchanged.
Nothing may depend on one server or system: it has to run on macOS and on any Linux, with only what `NEEDS` lists.

**Rule.** `cfo init --template cpp` gives a C++17 program with CMake: a library with the rules, a thin program on top, and tests without any
test framework to download.

`README.md` starts with `# @NAME@` and `@ABOUT@`, as in the pattern: CodeFO puts its header, badges and footer. `BADGES='...'` in `template.conf` names the main libraries that
`NEEDS` does not have, such as `FastAPI, SQLite 3`; no badge for Python, C++ or CMake versions already in `NEEDS`.

**Files**, all in `templates/projects/cpp/`:
- `template.conf`: `TITLE='C++17 program or game core: CMake, a pure library and tests'`, `TEST='sh check.sh'`, `NEEDS='cmake 3.16, c++ 8.0'`, `IGNORE='build/'`.
- `files/check.sh` (`#!/bin/sh`, `set -e`, `cd "$(dirname "$0")"`): `cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug > /dev/null`, `cmake --build build -j "${JOBS:-4}"`,
  `cd build && ctest --output-on-failure "$@"`.
- `files/CMakeLists.txt`: minimum 3.16, `project(app CXX)`, C++17 required, no extensions; `-Wall -Wextra -Werror` unless MSVC; library `core` from
  `src/core/*.cpp` (`file(GLOB ... CONFIGURE_DEPENDS)`), include folder `src`; program `@SLUG@` from `src/main.cpp`; `enable_testing()` and, for each
  `tests/test_*.cpp`, a program linked to `core` and an `add_test` with its name.
- `files/src/core/version.h` and `.cpp`: `namespace app { const char* version(); }`, `"0.1.0"`. `files/src/main.cpp`: `info` prints `@SLUG@ 0.1.0` and returns 0; anything else
  prints `usage: @SLUG@ info` to stderr and returns 2.
- `files/tests/check.h`: a macro `CHECK(cond)` that prints file, line and the expression to stderr and counts the failure, and `int check_result()`, 0 or 1 (it must not
  depend on `assert`, which a release build removes). `files/tests/test_version.cpp` uses it.
- `files/README.md`: `sh check.sh`, then `./build/@SLUG@ info`.
- `agents.md`: the lines of `cli`, for this layout: `src/core/` is pure (no input, output, clock or global state; random numbers come from a seed that is
  passed in); `src/main.cpp` only reads arguments and prints; a new file in `src/core/` or `tests/` needs no change in CMake; warnings are errors; ownership with values and
  `std::unique_ptr`, never `new`. It has a `Tests: ` item with `sh check.sh` and one test: `sh check.sh -R test_version`.

**First tasks** in `tasks/`, each with every section of the `cli` ones, all signatures, values and test names written out:
- `base-random` (small, code): `src/core/random.h/.cpp`, class `Random(std::uint64_t seed)`, SplitMix64 with its constants written out, `next()`, `below(n)` without bias
  (rejection; `below(0)` is 0), `chance(percent)`; the same seed gives the same numbers on every system; the test has the first three values of seed 0:
  `0xE220A8397B1DCDAF`, `0x6E789E6AA1B965F4`, `0x06C45D188009454F`.
- `base-config` (medium, code): `src/core/config.h/.cpp`, `parse_config(std::string_view text)` returns a struct with a `std::map<std::string, std::string>` and an
  `error` (empty when fine): lines `key = value`, `#` comments, empty lines, trimmed, CRLF accepted; no `=`, an empty key or a repeated key is
  `line 3: ...` and an empty map; helper `get_int(config, key, fallback)`, which returns the fallback for what is not a whole number that fits.
- `base-state` (medium, code, `Depends on: base-random base-config`): `src/core/state.h/.cpp`, `struct State { std::uint64_t tick; std::int64_t amount; Random random; }`,
  `make_state(config)` (`seed`, default 1; `start`, default 0) and `step(State&)` (tick + 1; amount + 1 with a chance of `50` percent), and the command
  `run FILE N` in `src/main.cpp` that prints `tick 100 amount 47`; two runs with the same seed are equal, two seeds differ within 100 steps.

**Tests.** The gate runs `tests/test_templates.sh`, which makes a project from every template and runs its tests. While you work:
`CFO_TEST_NETWORK=1 sh tests/test_templates.sh cpp`. It must end with 0 failed and must not say "not run: the tests of cpp".

**Out of scope.** Every file outside `templates/projects/cpp/`. More dependencies, linters, Docker, CI files.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
