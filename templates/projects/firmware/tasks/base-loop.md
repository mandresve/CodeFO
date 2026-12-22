# Task `base-loop`: the board obeys, answers and tells

Size: medium
Kind: code
Depends on: base-protocol base-control

**Context budget:** read `src/main.cpp`, `lib/core/src/protocol.h`, `lib/core/src/control.h` and `docs/PROTOCOL.md`, once each.

**Rule.** `loop()` never waits. Each time around it:
1. reads what `Serial.available()` has, at most 64 bytes, into the `LineReader`;
2. for a whole line: `S` in range sets the target and answers `A,S`; out of range, `E,range`; `P` is `alive` and answers `A,P`; any other valid line, `E,format`;
3. calls `update(millis())` and writes the output to the pin with `analogWrite`, 0 to 255, rounded, only when it changed;
4. each 100 ms sends `T` with the time and the output.

**Code.** Only `src/main.cpp`. `constexpr uint8_t kOutputPin = 9` for the Uno and `PA8` for the STM32 (`#if defined(ARDUINO_ARCH_STM32)`). `setup()` puts the pin at 0 before anything else.
A line is only sent when `Serial.availableForWrite()` has room for it; a reading that does not fit is left out, an answer is kept for the next time around.

**Tests.** `sh check.sh boards` ends well: it builds for the three boards without warnings in `src/`. In the report: the flash and RAM that each one uses.

**Out of scope.** Uploading it, other pins, changes to `lib/core`.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
