#include "core/world.h"

#include <algorithm>

namespace app {
namespace {

int moved(int from, bool back, bool forward) {
  const int direction = static_cast<int>(forward) - static_cast<int>(back);
  return std::clamp(from + direction * kPlayerStep, 0, kWorldSize);
}

}  // namespace

void step(World& world, const Input& input) {
  ++world.tick;
  world.x = moved(world.x, input.left, input.right);
  world.y = moved(world.y, input.up, input.down);
}

}  // namespace app
