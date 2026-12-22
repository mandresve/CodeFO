#include "check.h"
#include "core/world.h"

namespace {

app::World after(int steps, const app::Input& input) {
  app::World world;
  for (int i = 0; i < steps; ++i) {
    app::step(world, input);
  }
  return world;
}

app::Input keys(bool left, bool right, bool up, bool down) {
  app::Input input;
  input.left = left;
  input.right = right;
  input.up = up;
  input.down = down;
  return input;
}

void test_each_direction() {
  CHECK(after(3, keys(true, false, false, false)).x == 49700);
  CHECK(after(3, keys(false, true, false, false)).x == 50300);
  CHECK(after(3, keys(false, false, true, false)).y == 49700);
  CHECK(after(3, keys(false, false, false, true)).y == 50300);
  CHECK(after(3, keys(false, true, false, false)).y == 50000);
}

void test_opposite_keys_cancel() {
  const app::World world = after(10, keys(true, true, true, true));
  CHECK(world.x == 50000 && world.y == 50000);
  CHECK(world.tick == 10);
}

void test_it_stays_inside() {
  const app::World low = after(600, keys(true, false, true, false));
  CHECK(low.x == 0 && low.y == 0);
  const app::World high = after(600, keys(false, true, false, true));
  CHECK(high.x == app::kWorldSize && high.y == app::kWorldSize);
}

}  // namespace

int main() {
  test_each_direction();
  test_opposite_keys_cancel();
  test_it_stays_inside();
  return check_result();
}
