// The window: it reads the keys, tells the rules how much time has passed, and draws. It has no rules.
#include <algorithm>

#include "core/world.h"
#include "raylib.h"

namespace {

constexpr int kMostStepsInAFrame = 5;  // after a long stop the game goes on, it does not jump
constexpr float kPlayerSize = 0.04f;   // share of the side of the world
constexpr Color kBackground = {18, 22, 27, 255};
constexpr Color kGround = {28, 34, 41, 255};
constexpr Color kPlayer = {125, 183, 255, 255};

app::Input read_keys() {
  app::Input input;
  input.left = IsKeyDown(KEY_LEFT) || IsKeyDown(KEY_A);
  input.right = IsKeyDown(KEY_RIGHT) || IsKeyDown(KEY_D);
  input.up = IsKeyDown(KEY_UP) || IsKeyDown(KEY_W);
  input.down = IsKeyDown(KEY_DOWN) || IsKeyDown(KEY_S);
  return input;
}

void draw(const app::World& world) {
  const float side = static_cast<float>(std::min(GetScreenWidth(), GetScreenHeight()));
  const float left = (static_cast<float>(GetScreenWidth()) - side) / 2;
  const float top = (static_cast<float>(GetScreenHeight()) - side) / 2;
  const float size = side * kPlayerSize;
  const float room = (side - size) / static_cast<float>(app::kWorldSize);
  BeginDrawing();
  ClearBackground(kBackground);
  DrawRectangleRec({left, top, side, side}, kGround);
  DrawRectangleRec({left + static_cast<float>(world.x) * room, top + static_cast<float>(world.y) * room, size, size}, kPlayer);
  EndDrawing();
}

}  // namespace

int main() {
  SetConfigFlags(FLAG_WINDOW_RESIZABLE | FLAG_WINDOW_HIGHDPI | FLAG_VSYNC_HINT);
  InitWindow(960, 720, "@NAME@");
  app::World world;
  double waiting = 0;  // seconds that the rules have not seen yet
  while (!WindowShouldClose()) {
    constexpr double kStep = 1.0 / app::kStepsPerSecond;
    waiting = std::min(waiting + static_cast<double>(GetFrameTime()), kStep * kMostStepsInAFrame);
    const app::Input input = read_keys();
    for (; waiting >= kStep; waiting -= kStep) {
      app::step(world, input);
    }
    draw(world);
  }
  CloseWindow();
  return 0;
}
