# Task `tpl-c`: a project template for C libraries and programs

Size: medium
Kind: code
Depends on: tpl-cpp

**Context budget:** read `docs/TEMPLATES.md`, then every file under `templates/projects/cpp/`, once each: that is the pattern to copy, with the same style
and level of detail, tasks included. Do not read `bin/cfo` nor `tests/`.

**Data that is the same in every template.** Files say `@NAME@` (the project) and `@SLUG@` (the same in small letters with `-`). `@ABOUT@` only in
`README.md`. It has to run on macOS and on any Linux, with only what `NEEDS` lists, also on a machine without a screen or a serial port.

**Rule.** `cfo init --template c` gives a C11 library with a thin program on top and tests, portable to a microcontroller: the library neither allocates nor prints.

`README.md` starts with `# @NAME@` and `@ABOUT@`, as in the pattern: CodeFO puts its header, badges and footer. `BADGES='...'` in `template.conf` names the main libraries that
`NEEDS` does not have, such as `FastAPI, SQLite 3`; no badge for Python, C++ or CMake versions already in `NEEDS`.

**Files**, all in `templates/projects/c/`, each one the C version of the same file of `cpp`:
- `template.conf`: `TITLE='C11 library and program: CMake, portable, ready for embedded'`, `TEST='sh check.sh'`, `NEEDS='cmake 3.16, cc 8.0'`, `IGNORE='build/'`, `BADGES='C 11'`. No `QUESTIONS`.
- `files/check.sh`: the one of `cpp`, and `-DSANITIZE=ON` in the configuration.
- `files/CMakeLists.txt`: as in `cpp` (the fixed target name `program` too), `project(app C)`, `C_STANDARD 11`, no extensions, `-Wall -Wextra -Wconversion -Wshadow -Werror` unless MSVC; the option `SANITIZE` (OFF) adds `-fsanitize=address,undefined -fno-sanitize-recover=all` to compile and link, only when
  `check_c_source_compiles` with those flags works (some systems do not have the libraries).
- `files/src/core/version.h/.c` (`const char *app_version(void);`), `files/src/main.c`, `files/tests/check.h` (valid C11; the count is `static`), `files/tests/test_version.c`.
- `files/README.md`, `agents.md`: the lines of `cpp` for C: public names start with `app_`; sizes are `size_t` and go with their pointer; each function that can fail returns `enum app_status` and writes its result through a pointer, only when it goes well; `src/core/` has no `malloc`, `printf`, globals nor
  arrays of variable length: the caller gives the memory; whole numbers of fixed width (`<stdint.h>`); check before the arithmetic that could overflow; the tests run with the address and undefined behaviour sanitizers.

**First tasks** in `tasks/`, with every section of the `cpp` ones, all signatures, values and test names written out:
- `base-ring` (small, code): `src/core/ring.h/.c`: `struct app_ring` over an array of `uint8_t` given by the caller; `init`, `push`, `pop`, `count`; full and empty are a status, nothing is overwritten; safe for one writer in an interrupt and one reader (C11 `_Atomic` indexes, with the order written out).
- `base-parse` (medium, code): `src/core/parse.h/.c`: `app_parse_i32(const char *text, size_t length, int32_t *out)`: sign, digits, nothing else; the whole range of 32 bits; empty, spaces, a lone sign, other characters and a number that does not fit are different statuses; `text` need not end in zero.
- `base-filter` (medium, code, `Depends on: base-ring`): `src/core/filter.h/.c`: moving average of the last N `int32_t` with a sum in `int64_t` and memory by the caller, and a median of 3 or 5; exact results for given sequences, the extremes of 32 bits included.

**Tests.** The gate runs `tests/test_templates.sh`, which makes a project from every template and runs its tests. While you work:
`CFO_TEST_NETWORK=1 sh tests/test_templates.sh c`. It must end with 0 failed and must not say "not run: the tests of c".

**Out of scope.** Every file outside `templates/projects/c/`. More dependencies, linters, Docker, CI files.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
