#include "checksum.h"

namespace core {
uint8_t checksum(const char* body, size_t length) {
  uint8_t sum = 0;
  for (size_t i = 0; i < length; ++i) {
    sum = static_cast<uint8_t>(sum ^ static_cast<uint8_t>(body[i]));
  }
  return sum;
}
}  // namespace core
