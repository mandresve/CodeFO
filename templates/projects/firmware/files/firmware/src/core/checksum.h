#pragma once

#include <stddef.h>
#include <stdint.h>

namespace core {
// The XOR of every character: the two digits after the * of a line (docs/PROTOCOL.md).
uint8_t checksum(const char* body, size_t length);
}  // namespace core
