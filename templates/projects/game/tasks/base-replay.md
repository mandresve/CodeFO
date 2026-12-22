# Task `base-replay`: a game can be written down and played again

Size: small
Kind: code

**Context budget:** read `src/core/world.h`, `tests/test_world.cpp` and `tests/check.h`, once each.

**Rule.** One letter for the keys of each step: `a` plus 1 for left, 2 for right, 4 for up and 8 for down: from `a` (nothing) to `p` (all). The same letter two or more times in a row is written once with how many: `a120f3a`.

**Code.** A new file pair, `src/core/replay.h` and `src/core/replay.cpp`:
- `std::string write_replay(const std::vector<Input>& inputs)`.
- `struct Replay { std::vector<Input> inputs; std::string error; };` and `Replay read_replay(std::string_view text)`. An error empties `inputs` and says `position 3: ...` (the first character is 1): another character, a number without its letter, 0, 1 or a leading zero, or over 1000000 steps in all, which is checked before
  making room for them.
- `World play(const World& start, const std::vector<Input>& inputs)`.

**Tests.** `tests/test_replay.cpp`: `test_the_letters` (all sixteen), `test_repeats`, `test_there_and_back` (1000 inputs from a small formula), `test_empty`, `test_bad_texts_say_where` (`q`, `5a`, `a0`, `a1`, `a02`, `a b`), `test_too_long_is_refused` (`a999999999999999999999`), `test_playing_it_gives_the_same_world`.

**Out of scope.** Files, keys to record or play it in the window.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
