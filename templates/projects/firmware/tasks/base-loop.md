# Task `base-loop`: the board obeys, answers and tells

Size: medium
Kind: code
Depends on: base-protocol base-control

**Context budget:** read `firmware/firmware.ino`, `firmware/pins.h`, `firmware/src/core/protocol.h`, `firmware/src/core/control.h` and `docs/PROTOCOL.md`, once each.

**Rule.** `loop()` never waits. Each time around it:
1. reads what `Serial.available()` has, at most 64 bytes, into the `LineReader`;
2. for a whole line: `S` in range sets the target and answers `A,S`; out of range, `E,range`; `P` is `alive` and answers `A,P`; any other valid line, `E,format`;
3. calls `update(millis())` and writes the output to the pin with `analogWrite`, 0 to 255, rounded, only when it changed;
4. each 100 ms sends `T` with the time and the output.

**Code.** Only `firmware/firmware.ino`. The pin is `kOutputPin` of `firmware/pins.h`; it stays at 0 until the first order.
A line is only sent when `Serial.availableForWrite()` has room for it; a reading that does not fit is left out, an answer is kept for the next time around. On the Uno R4 WiFi (`#if defined(ARDUINO_UNOR4_WIFI)`) that function always says 0: there, lines are written at once.

**Tests.** `sh check.sh board` ends well, without warnings in `firmware/`; the captain runs `sh check.sh boards`. In the report: the flash and RAM that it uses.

**Out of scope.** Uploading it, other pins, changes to `firmware/src/core/`.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
