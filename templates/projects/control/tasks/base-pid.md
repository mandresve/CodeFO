# Task `base-pid`: the PID that can go to a board

Size: medium
Kind: code

**Context budget:** read `app/proportional.py`, `app/loop.py`, `app/plant.py` and `tests/test_loop.py`, once each.

**Rule.** With `e = target - measured`, the output is `u = kp * e + I + D`, inside `low..high`.

**Code.** A new file, `app/pid.py`: `class Pid(kp, ki, kd, low, high, filter_s=0.0)`; negative `filter_s` or `low >= high` is a `ValueError`. In each `step`, in this order:
1. `measured` not finite: return `low`; nothing inside changes.
2. The derivative is of the measurement, so a jump of the target does not kick: `raw = -(measured - last) / dt_s` (0 in the first step), and `d += (raw - d) * dt_s / (filter_s + dt_s)`; `D = kd * d`.
3. `candidate = I + ki * e * dt_s`; `u = kp * e + candidate + D`. When `u` is over `high` and `e > 0`, or under `low` and `e < 0`, `I` stays as it was and `u` is computed again with it; else `I = candidate`.
4. Return `u` cut to the limits.
- `reset()` empties it. `start_from(output, target, measured)`: from manual to automatic without a jump: `I = output - kp * e`, `last = measured`, `d = 0`.

**Tests.** `tests/test_pid.py`: `test_a_sequence_by_hand` (`kp` 2, `ki` 1, `kd` 0.5, no filter, `dt_s` 1, limits ±100, target 10, measured 0, 4, 7: outputs 30, 26, 23.5), `test_no_final_error` (`FirstOrder(2, 1)`, 20 s: under 0.001), `test_limits`,
`test_no_windup` (a target that cannot be reached for 20 s, then one that can: it is within 5 % in under 3 s), `test_a_jump_of_the_target_does_not_kick` (only the parts of `kp` and `ki` change), `test_from_manual_without_a_jump`, `test_not_finite_changes_nothing`,
`test_a_plant_30_percent_away_is_still_stable` (gain and time constant by 0.7 and 1.3, with noise and a delay of 0.1 s).

**Out of scope.** Tuning by itself, cascade, figures.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
