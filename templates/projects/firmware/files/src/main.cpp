// The board: it only reads and writes pins and the serial port. The logic is in lib/core, where it is tested.
#include <Arduino.h>
#include <checksum.h>
#include <stdio.h>
#include <string.h>

constexpr uint32_t kReadingPeriodMs = 100;

static uint32_t last_reading = 0;

static void send(const char* body) {
  const uint8_t sum = core::checksum(body, strlen(body));
  Serial.print(body);
  Serial.print('*');
  if (sum < 16) Serial.print('0');
  Serial.println(sum, HEX);
}

void setup() {
  Serial.begin(115200);
}

void loop() {
  const uint32_t now = millis();
  if (static_cast<uint32_t>(now - last_reading) >= kReadingPeriodMs) {
    last_reading += kReadingPeriodMs;
    char body[24];
    snprintf(body, sizeof body, "T,%lu,0", static_cast<unsigned long>(now));
    send(body);
  }
}
