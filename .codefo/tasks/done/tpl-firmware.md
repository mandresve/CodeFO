# Task `tpl-firmware`: a project template for microcontroller firmware (Arduino and STM32, with PlatformIO)

Size: medium
Kind: code
Depends on: tpl-api tpl-cpp

**Context budget:** read `docs/TEMPLATES.md`, then every file under `templates/projects/cpp/`, once each: that is the pattern to copy, with the same style
and level of detail, tasks included. Read also `templates/parts/pycheck/files/check.sh` and `templates/parts/serial/files/docs/PROTOCOL.md`. Do not read `bin/cfo` nor `tests/`.

**Data that is the same in every template.** Files say `@NAME@` (the project) and `@SLUG@` (the same in small letters with `-`). `@ABOUT@` only in
`README.md`. It has to run on macOS and on any Linux, with only what `NEEDS` lists, also on a machine without a screen or a serial port.

**Rule.** `cfo init --template firmware` gives a C++17-style project (the AVR compiler only has C++11 and no standard library: `lib/core` uses neither exceptions, `new`, nor
`std::`) that builds for an Arduino Uno and an STM32F103, with its logic tested on the computer, without a board.

`README.md` starts with `# @NAME@` and `@ABOUT@`, as in the pattern: CodeFO puts its header, badges and footer. `BADGES='...'` in `template.conf` names the main libraries that
`NEEDS` does not have, such as `FastAPI, SQLite 3`; no badge for Python, C++ or CMake versions already in `NEEDS`.

**Files**, all in `templates/projects/firmware/`; `docs/PROTOCOL.md` comes from the shared part `serial`: do not copy it.
- `template.conf`: `TITLE='Firmware: Arduino and STM32 with PlatformIO, C++ tested without a board'`, `TEST='sh check.sh'`, `NEEDS='python3 3.9, c++ 8.0'`, `INCLUDE='serial'`, `NETWORK=1` with the comment of
  `api`, `IGNORE='.pio/'`. No `QUESTIONS`.
- `files/check.sh` (`set -e`, `cd` to its folder): uses `pio` when it is on the PATH; else `.venv/bin/pio`, installed as in that `check.sh` from `files/requirements.txt`
  (`platformio>=6.1,<7`). Then `pio test -e native`. With the argument `boards` it also runs `pio run -e uno -e bluepill -e nucleo_f446re` (the first time it downloads the compilers).
- `files/platformio.ini`: `[env]` with `monitor_speed = 115200`; `uno` (atmelavr), `bluepill` (ststm32, board `bluepill_f103c8`) and `nucleo_f446re` (ststm32), all `framework = arduino` and
  `test_ignore = *`; `native` (platform `native`, `test_framework = unity`, `build_flags = -std=c++11 -Wall -Wextra -Werror`). A comment says how to add a board.
- `files/lib/core/src/checksum.h` and `.cpp`: `uint8_t checksum(const char* body, size_t length)`, the XOR of the protocol. `files/lib/core/library.json`: name `core`, every platform and framework.
- `files/src/main.cpp`: Arduino; `setup()` opens `Serial` at 115200, `loop()` sends `T,<ms>,0*HH` every 100 ms with `millis()` and unsigned subtraction, never `delay()`.
- `files/test/test_checksum/test_checksum.cpp`: Unity, the seven examples and sums in `PROTOCOL.md`, and an empty body.
- `files/README.md`: `sh check.sh`, `sh check.sh boards`, `pio run -e uno -t upload`, `pio device monitor`; and that `hmi` and `webhmi` speak the same protocol.
- `agents.md`: `lib/core/` is pure (no `Arduino.h`, no clock: the time comes in as a parameter), `src/` only reads pins and calls it; no `delay`, `String`, `malloc` nor `float`; compare times only as
  `uint32_t(now - then) >= period`; interrupts only set a flag; the output starts off. The crew never uploads to a board: a person does. It has a `Tests: ` item with `sh check.sh`.

**First tasks** in `tasks/`, with every section of the `cpp` ones, all signatures, values and test names written out:
- `base-protocol` (medium, code): `lib/core/src/protocol.h/.cpp`: `class LineReader` with `bool feed(char c)` (true when a whole valid line is ready; a line over 64 characters is dropped to its end) and
  `const char* body()`, a `uint16_t dropped()`; `parse_order(body, Order&)` (`S` with its value, `P`; else `format`); writers for `T`, `A` and `E` into a given buffer, which return the length, or 0 if it does not fit. The extremes of 32 bits are tested.
- `base-control` (medium, code): `lib/core/src/control.h/.cpp`: `class Control`: target between `0` and `100000`, else refused and unchanged; a ramp of at most `10000` each second; 3 seconds without
  `alive(now)` turn the output to 0 at once, until the next target; right when `now` goes back to 0. Tests give the time by hand.
- `base-loop` (medium, code, `Depends on: base-protocol base-control`): `src/main.cpp` joins them: reads what `Serial` has without waiting, answers `A` and `E`, writes the output with PWM on `LED_BUILTIN` (or
  a `constexpr` pin), sends `T` every 100 ms. Done also needs `sh check.sh boards`.

**Tests.** The gate runs `tests/test_templates.sh`, which makes a project from every template and runs its tests. While you work:
`CFO_TEST_NETWORK=1 sh tests/test_templates.sh firmware`. It must end with 0 failed and must not say "not run: the tests of firmware".

**Out of scope.** Every file outside `templates/projects/firmware/`. More dependencies, linters, Docker, CI files.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
