# The boards

The name is the one of `platformio.ini`. Sizes as PlatformIO gives them: what is left for the program.

| Name | Microcontroller | MHz | Flash | RAM | Pins | `Serial` goes by |
|---|---|---|---|---|---|---|
| `mega` | ATmega2560 | 16 | 248 KB | 8 KB | 5 V | USB |
| `uno` | ATmega328P | 16 | 31.5 KB | 2 KB | 5 V | USB, and pins 0 and 1 |
| `nano` | ATmega328P | 16 | 30 KB | 2 KB | 5 V | USB, and pins 0 and 1 |
| `leonardo`, `micro` | ATmega32U4 | 16 | 28 KB | 2.5 KB | 5 V | USB; pins 0 and 1 are `Serial1` |
| `uno_r4_minima`, `uno_r4_wifi` | RA4M1, Cortex-M4F | 48 | 256 KB | 32 KB | 5 V | USB; pins 0 and 1 are `Serial1` |
| `nucleo_f401re` | STM32F401RE | 84 | 512 KB | 96 KB | 3.3 V | the USB of its ST-Link |
| `nucleo_f411re` | STM32F411RE | 100 | 512 KB | 128 KB | 3.3 V | the USB of its ST-Link |
| `nucleo_f446re` | STM32F446RE | 180 | 512 KB | 128 KB | 3.3 V | the USB of its ST-Link |
| `nucleo_f429zi` | STM32F429ZI | 180 | 2 MB | 192 KB | 3.3 V | the USB of its ST-Link |
| `blackpill_f401cc` | STM32F401CC | 84 | 256 KB | 64 KB | 3.3 V | its USB |
| `blackpill_f411ce` | STM32F411CE | 100 | 512 KB | 128 KB | 3.3 V | its USB |
| `disco_f407vg` | STM32F407VG | 168 | 1 MB | 128 KB | 3.3 V | its micro USB, not the one of the ST-Link |
| `bluepill_f103c8` | STM32F103C8, Cortex-M3 | 72 | 64 KB | 20 KB | 3.3 V | pins PA9 (TX) and PA10 (RX) |

**5 V and 3.3 V do not mix.** An output of 5 V needs a level shifter, or a divider, before a pin of an STM32: some stand 5 V as digital inputs, none as analog ones; the datasheet says which.
No pin moves a motor, a relay or a valve by itself: it goes through a driver with its own supply and a common ground.

## Arduino Mega

- **PWM** (`analogWrite`): 2 to 13 and 44 to 46. **Interrupts** (`attachInterrupt`): 2, 3, 18, 19, 20, 21. **Analog:** A0 to A15, 10 bits.
- **Serial ports:** `Serial1` 19 RX, 18 TX; `Serial2` 17, 16; `Serial3` 15, 14. **I2C:** 20 SDA, 21 SCL (they are also interrupts). **SPI:** 50 MISO, 51 MOSI, 52 SCK, 53 SS.
- **Timers:** 0 is of `millis()` (PWM of 4 and 13): never touch it. 1 is 11 and 12; 2 is 9 and 10; 3 is 2, 3 and 5; 4 is 6, 7 and 8; 5 is 44, 45 and 46. A timer used for something else takes the PWM of its pins; `Servo` starts with timer 5, `tone()` uses 2.

## Every AVR (Mega, Uno, Nano, Leonardo, Micro)

- `int` has 16 bits: use `int32_t` and `uint32_t`, and write `1000UL * 60`. There is no FPU, and `double` is the same as `float`.
- Fixed texts stay in flash with `F("...")`, and tables with `PROGMEM`; else they take RAM. A variable of more than 8 bits that an interrupt changes is read with the interrupts off.
- Opening the port of a Mega, Uno or Nano restarts the board: it is silent for a second or two. The Leonardo and the Micro do not restart.

## STM32F4

- **FPU of single precision:** `float` is fast, `double` is not. Write `0.5f`, `sinf()`. `analogRead` gives 10 bits until `analogReadResolution(12)`.
- **Timers** are used through `HardwareTimer`. `tone()` and `Servo` take TIM10 and TIM11 (F401, F411), or TIM6 and TIM7 (F407, F429, F446). Not every F4 has the same ones: the F401 and F411 do not have TIM6, 7, 8, 12, 13 nor 14.
- An interrupt has a priority, and `HAL_Delay()` or `millis()` do not move on inside one that is more urgent than theirs.
- `analogWrite` works on the pins with a timer. Pins that are taken: PA13 and PA14 (ST-Link) on all; PA2 and PA3 (`Serial`) on the Nucleo of 64 pins; PA11 and PA12 where `Serial` is the USB.
- **Debugging**, with an ST-Link: `pio debug --interface=gdb -x .pioinit`, or the button of the editor.

## Another F4

`pio boards stm32f4` lists them all. Copy an `[env:...]` of `platformio.ini`, add a line here, look for its free pins in `firmware/pins.h`, and run `sh check.sh boards`.
