# Task `base-state`: a state that steps forward, run from the command line

Size: medium
Kind: code
Depends on: base-random base-config

**Context budget:** read `src/core/random.h`, `src/core/config.h`, `src/main.cpp` and `tests/check.h`, once each.

**Rule.** A state with a tick, an amount and a random number generator:

| Function | Does |
|---|---|
| `make_state(config)` | `tick` is the config's `start`, default 0; `amount` 0; `Random` with the config's `seed`, default 1 |
| `step(state)` | `tick` + 1; `amount` + 1 with a chance of `50` percent |

The command `run FILE N` reads the config from `FILE`, makes the state, steps it `N` times and prints `tick 100 amount 47`
(the real numbers). A file that does not exist or a config error is one line on stderr and exit code 1; a wrong `N` is
exit code 2. Two runs with the same seed are equal; two seeds differ within 100 steps.

**Code.** A new file pair, `src/core/state.h` and `src/core/state.cpp`:
- `struct State { std::uint64_t tick; std::int64_t amount; Random random; }`.
- `State make_state(const Config& config)`, `void step(State& state)`.
- In `src/main.cpp`, the command `run FILE N`: it reads the file, parses it, makes the state, steps it `N` times and
  prints `tick <tick> amount <amount>`.

**Tests.** `tests/test_state.cpp`: `test_make_state_defaults` (no `seed`, no `start`: tick 0, amount 0, the numbers of seed 1),
`test_make_state_reads_seed_and_start`, `test_step_increments_the_tick`, `test_amount_grows_about_half_of_the_steps`
(1000 steps: between 450 and 550), `test_same_seed_two_runs_are_equal`, `test_two_seeds_differ_within_100_steps`
(seeds 1 and 2, 100 steps each: the amount after some step is not the same; only the last one could be equal by chance).

**Out of scope.** Saving the state, other commands, other chances.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
