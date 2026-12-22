# Task `base-adaptive`: a controller that adjusts itself to a plant it does not know

Size: medium
Kind: code

**Context budget:** read `app/proportional.py`, `app/loop.py`, `app/plant.py` and `tests/test_loop.py`, once each.

**Rule.** Model reference adaptive control of a first order plant whose gain is positive and unknown, with the rule of Lyapunov. The reference model is `ym' = (target - ym) / model_s`. With `r` the target, `y` the measurement and `e = y - ym`:
`u = th1 * r - th2 * y`, `th1' = -gamma * e * r`, `th2' = gamma * e * y`.

**Code.** A new file, `app/adaptive.py`: `class Adaptive(model_s, gamma, low, high, highest=20.0, dead_zone=0.0)`; `model_s`, `gamma` and `highest` over 0. In each `step`:
1. Not finite: return `low`; nothing inside changes.
2. `e = measured - ym`. When `abs(e) > dead_zone` and the last output was not cut by a limit, `th1` and `th2` move by their rule × `dt_s`, and are cut to `0..highest`.
3. `ym` moves on `dt_s`, exactly: `ym = target + (ym - target) * exp(-dt_s / model_s)`.
4. Return `u` with the new values, cut to the limits.
- `reset()` leaves `th1`, `th2` and `ym` at 0. The three can be read.

**Tests.** `tests/test_adaptive.py`, with a target that jumps between 1 and 2 each 10 s, `dt_s` 0.01: `test_it_follows_the_model` (after 100 s, the mean of `abs(y - ym)` over 20 s is under 0.05), `test_it_follows_after_the_plant_changes` (gain × 1.5 and time constant × 0.7 half way, the same measure),
`test_the_parameters_stay_inside_with_noise`, `test_nothing_moves_inside_the_dead_zone`, `test_nothing_moves_while_the_output_is_cut`, `test_not_finite_changes_nothing`. If a measure is not reached, say in the report what you got and with which `gamma`; do not loosen the test.

**Out of scope.** Plants of a higher order, a gain that may be negative, estimating the plant.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
