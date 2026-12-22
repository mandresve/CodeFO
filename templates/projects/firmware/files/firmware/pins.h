// What changes from one board to another. Only pins that every other part may use: docs/BOARDS.md.
#pragma once

#include <Arduino.h>

// The output, with PWM.
#if defined(ARDUINO_NUCLEO_F429ZI)
constexpr uint32_t kOutputPin = PD15;  // D9: PA8 goes to its USB connector
#elif defined(ARDUINO_ARCH_STM32)
constexpr uint32_t kOutputPin = PA8;  // D7 on the Nucleo of 64 pins
#else
constexpr uint8_t kOutputPin = 9;
#endif
