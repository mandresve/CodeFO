# Task `base-fuzzy`: a controller made of rules

Size: medium
Kind: code

**Context budget:** read `app/proportional.py`, `app/loop.py` and `tests/test_loop.py`, once each.

**Rule.** Zero order Sugeno on the error and its change, with five sets each: `NB NS ZE PS PB`, triangles with their tops at -1, -0.5, 0, 0.5 and 1 that cross at 0.5; the first and the last stay at 1 further out. The table, outputs in -1..1:

| error \ change | NB | NS | ZE | PS | PB |
|---|---|---|---|---|---|
| **NB** | -1 | -1 | -1 | -0.5 | 0 |
| **NS** | -1 | -0.75 | -0.5 | 0 | 0.5 |
| **ZE** | -0.75 | -0.5 | 0 | 0.5 | 0.75 |
| **PS** | -0.5 | 0 | 0.5 | 0.75 | 1 |
| **PB** | 0 | 0.5 | 1 | 1 | 1 |

**Code.** A new file, `app/fuzzy.py`:
- `degrees(x)` returns the five degrees of `x`; they add up to 1.
- `infer(error, change)`: the sum of degree × degree × output over the 25 rules (the weights add up to 1, so there is nothing to divide).
- `class Fuzzy(error_scale, change_scale, output_scale, low, high)`: `step` gives `e = (target - measured) / error_scale`, `change = (e - last) / dt_s / change_scale` (0 in the first step), `u += infer(e, change) * output_scale * dt_s` and cuts `u`, which is what it keeps, to the limits. Scales must be over 0.
  Not finite: return `low`; nothing inside changes. `reset()` leaves `u` at 0, or at the nearest limit.

**Tests.** `tests/test_fuzzy.py`: `test_the_degrees_add_up_to_one` (-3 to 3 by 0.01), `test_a_calculation_by_hand` (error 0.25, change 0: 0.25; error 0.25, change 0.25: 0.4375), `test_zero_in_zero_out`, `test_the_surface_is_odd`, `test_the_surface_has_no_jumps` (steps of 0.01 move it under 0.03),
`test_far_inputs_are_the_edge`, `test_it_reaches_the_target` (`FirstOrder(1, 1)`, with scales that you choose and say in the test), `test_limits_and_not_finite`.

**Out of scope.** Learning the rules, other shapes, a library of fuzzy logic.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
