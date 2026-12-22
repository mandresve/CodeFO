// The rules of the game. No window, no clock, no float: the same inputs always give the same world.
#pragma once

#include <cstdint>

namespace app {

constexpr int kStepsPerSecond = 60;
constexpr int kWorldSize = 100000;  // thousandths of a unit, on each side
constexpr int kPlayerStep = 100;    // how far the player goes in one step

struct Input {
  bool left = false;
  bool right = false;
  bool up = false;
  bool down = false;
};

struct World {
  std::uint64_t tick = 0;
  int x = kWorldSize / 2;
  int y = kWorldSize / 2;  // 0 is the top
};

void step(World& world, const Input& input);

}  // namespace app
