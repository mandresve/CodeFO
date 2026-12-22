# Task `base-control`: the output goes to its target slowly, and off when nobody is there

Size: medium
Kind: code

**Context budget:** read `docs/PROTOCOL.md` (its last paragraph), `firmware/src/core/checksum.h` and `test/test_checksum/test_checksum.cpp`, once each.

**Rule.** The output is in thousandths of a percent, from `0` to `100000`.
- It moves to the target at most `10000` each second, in whole steps of the time that passed: 10 for each millisecond.
- After 3000 ms without `alive`, output and target are 0 at once. They stay there until the next `set_target`; `alive` alone does not bring them back.

**Code.** `firmware/src/core/control.h` and `control.cpp`, in `namespace core`: `class Control`:
- `explicit Control(uint32_t now)`: output and target 0.
- `bool set_target(int32_t target, uint32_t now)`: false outside the range, and nothing changes; true also counts as `alive`.
- `void alive(uint32_t now)`.
- `int32_t update(uint32_t now)`: moves the output and returns it. Calls more than 10 seconds apart move it as 10 seconds do, so nothing overflows.
- Times are only compared as `uint32_t(now - then) >= period`.

**Tests.** `test/test_control/test_control.cpp`, the time given by hand: `test_it_starts_off`, `test_the_ramp_up_and_down` (target 20000: after 500 ms 5000, after 2000 ms 20000, with `alive` in between), `test_it_never_passes_the_target`, `test_targets_out_of_range` (-1, 100001),
`test_silence_turns_it_off_at_once` (2999 ms: still on; 3000: 0), `test_alive_alone_does_not_turn_it_on_again`, `test_the_clock_goes_back_to_0` (it starts at `0xFFFFFF00`).

**Out of scope.** A closed loop, pins, `firmware/firmware.ino`.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
