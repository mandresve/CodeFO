# Task `base-random`: the same seed gives the same numbers on every system

Size: small
Kind: code

**Context budget:** read `src/core/version.h`, `src/core/version.cpp` and `tests/test_version.cpp`, once each. Nothing else is needed.

**Rule.** A class `Random` in `src/core/` that gives the same numbers for the same seed on every system: SplitMix64.

**Code.** A new file pair, `src/core/random.h` and `src/core/random.cpp`:
- `class Random` with `Random(std::uint64_t seed)` and `std::uint64_t next()`.
- `next()` is SplitMix64: `state += 0x9E3779B97F4A7C15`, then mix `z = state`:
  `z ^= z >> 30; z *= 0xBF58476D1CE4E5B9; z ^= z >> 27; z *= 0x94D049BB133111EB; z ^= z >> 31`, and return `z`.
- `std::uint64_t below(std::uint64_t n)`: a number from 0 to n-1 without bias: draw `r = next()` again while `r < (0 - n) % n` (unsigned), then `r % n`. `below(0)`
  is 0 and draws nothing.
- `bool chance(std::uint64_t percent)`: `below(100) < percent`.

**Tests.** `tests/test_random.cpp`: `test_seed_zero_gives_the_first_three` (the first three `next()` of seed 0 are
`0xE220A8397B1DCDAF`, `0x6E789E6AA1B965F4`, `0x06C45D188009454F`), `test_below_never_reaches_n`, `test_below_zero_is_zero`,
`test_chance_bounds` (0 never, 100 always), `test_same_seed_same_numbers`.

**Out of scope.** Other distributions, persisting the seed, using it in `src/main.cpp` (task `base-state`).

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
