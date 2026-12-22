# Task `base-tick`: an exact millisecond, from a timer of the board

Size: medium
Kind: code

Only for a project that samples or controls at an exact rate: else the captain deletes this task.

**Context budget:** read `firmware/pins.h` and the parts of `docs/BOARDS.md` about timers, once each. Nothing else is needed.

**Rule.** An interrupt counts 1000 times each second. It only counts; `loop()` does the work. `millis()` and the PWM of `kOutputPin` go on working.

**Code.** `firmware/tick.h` and `firmware/tick.cpp`: `void tick_begin()` and `uint32_t tick_count()`, which reads the counter with the interrupts off. The counter is `static volatile uint32_t`, and grows with `ticks = ticks + 1`.
- AVR, mode CTC, prescaler 64, top 249 (16 MHz / 64 / 250), the timer stopped while it is set: `__AVR_ATmega2560__` timer 5 (`TIMER5_COMPA_vect`; it takes the PWM of 44 to 46), `__AVR_ATmega32U4__` timer 3 (pin 5), `__AVR_ATmega328P__` timer 2 (pins 3 and 11; its mode is `WGM21` in `TCCR2A`, and its 64 is only `CS22`).
- `ARDUINO_ARCH_STM32`: `static HardwareTimer timer(TIM3)` (it takes the PWM of PA6, PA7, PB0 and PB1), `setOverflow(1000, HERTZ_FORMAT)`, `attachInterrupt`, `resume`.
- `ARDUINO_ARCH_RENESAS`: `FspTimer`, with `get_available_timer(type)` (under 0: there is none, return), `begin(TIMER_MODE_PERIODIC, type, channel, 1000.0f, 50.0f, callback)`, `setup_overflow_irq()`, `open()` and `start()`.
- `tone()` uses the same timer as this on the Uno, the Nano, the Leonardo, the Micro and the Blue Pill: say so in a comment.
- Another one: `#error` with the name of the file to complete.
- `firmware/firmware.ino`: `setup()` calls `tick_begin()`. Nothing else changes.

**Tests.** `sh check.sh board` ends well, without warnings in `firmware/`; the captain runs `sh check.sh boards`. In the report, for the person with the board: how to check it, comparing `tick_count()` with `millis()` for a minute.

**Out of scope.** Other rates, a control loop, reading sensors.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
