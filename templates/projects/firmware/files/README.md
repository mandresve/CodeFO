# @NAME@

@ABOUT@

```sh
sh check.sh             # the logic, tested on this computer: no board needed
sh check.sh board       # and build it for the board of this project, @BOARD@
sh check.sh boards      # and for every board of platformio.ini
pio run -t upload       # with the board connected and in sight
pio device monitor      # the readings: T,<ms>,<value>*<sum>
```

**With the Arduino IDE:** open `firmware/firmware.ino`, choose the board and the port, and upload. The tests stay in `check.sh`. An STM32 needs its boards once: in the preferences, add the URL
`https://github.com/stm32duino/BoardManagerFiles/raw/main/package_stmicroelectronics_index.json`, and install *STM32 MCU based boards*; for a Black Pill or a Discovery choose *USB support: CDC*.
With `arduino-cli`: `arduino-cli compile --fqbn arduino:avr:mega firmware`.

It needs Python 3.9 or newer and a C++ compiler. Without PlatformIO on the PATH, `check.sh` installs it in `.venv`, and then `pio` is `.venv/bin/pio`.
Another board: change `default_envs` in `platformio.ini`; for only one time, `pio run -e nucleo_f446re -t upload`. Pins, timers and limits of each one: `docs/BOARDS.md`.
A panel made with CodeFO's `hmi` or `webhmi` template speaks the same protocol, `docs/PROTOCOL.md`.
