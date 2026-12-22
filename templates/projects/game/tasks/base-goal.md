# Task `base-goal`: something to go for, against the clock

Size: medium
Kind: code
Depends on: base-random base-replay

**Context budget:** read `src/core/world.h`, `src/core/world.cpp`, `src/core/random.h`, `src/core/replay.h`, `src/main.cpp`, `tests/test_world.cpp` and `docs/DESIGN.md`, once each.

**Rule.** A thing to collect is at a random place. Under 3000 from the player it gives 1 point and appears at another place, never within 5000 of the player. After 60 seconds (3600 steps) the game is over and nothing changes any more, not even the tick.

**Code.**
- `src/core/world.h` and `.cpp`: `World` gets `Random random`, `int goal_x`, `int goal_y`, `int points`, and `bool over() const`; `World make_world(std::uint64_t seed)` takes the place of `World{}` everywhere, `play` and the tests included. The numbers are `constexpr` with a name.
- Distances are compared squared, in `std::int64_t`. A place is two draws of `below(kWorldSize + 1)`, x first, tried again until it is far enough. In a step the player moves first, then it is collected.
- `src/main.cpp`: a seed from `std::random_device`; the thing as a circle; points and seconds left (rounded up) at the top, at least 24 points high at 720 lines; at the end `Points: 7` and `Press Enter to play again`, which starts with a new seed.

**Tests.** In `tests/test_world.cpp`: `test_the_same_seed_the_same_game`, `test_the_goal_is_inside_and_far` (200 seeds), `test_collecting_gives_a_point_and_moves_it`, `test_the_edge_of_the_distance` (3000 does not collect, 2999 does), `test_it_ends_after_3600_steps_and_stays`.
`cmake -S . -B build-game -DGAME_WINDOW=ON && cmake --build build-game --target program` ends well where raylib can be downloaded; if not, say so in the report.

**Out of scope.** Sound, records of points, levels.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
