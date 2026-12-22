# Task `tpl-control`: a project template for control systems: classic, fuzzy and adaptive

Size: medium
Kind: code
Depends on: tpl-research

**Context budget:** read `docs/TEMPLATES.md`, then every file under `templates/projects/research/`, once each: that is the pattern to copy, with the same style
and level of detail, tasks included. Do not read `bin/cfo` nor `tests/`.

**Data that is the same in every template.** Files say `@NAME@` (the project) and `@SLUG@` (the same in small letters with `-`). `@ABOUT@` only in
`README.md`. It has to run on macOS and on any Linux, with only what `NEEDS` lists, also on a machine without a screen or a serial port.

**Rule.** `cfo init --template control` gives a project to design controllers, try them against a simulated plant and carry them to a board. `check.sh`, `conftest.py` and the notebooks come from the shared parts: do not copy them. Python 3.9: `Optional[str]`, never `str | None`.

`README.md` starts with `# @NAME@` and `@ABOUT@`, as in the pattern: CodeFO puts its header, badges and footer. `BADGES='...'` in `template.conf` names the main libraries that
`NEEDS` does not have, such as `FastAPI, SQLite 3`; no badge for Python, C++ or CMake versions already in `NEEDS`.

**Files**, all in `templates/projects/control/`:
- `template.conf`: `TITLE='Control: PID, fuzzy and adaptive, simulated first and ready for a board'`, the rest as `research`, `INCLUDE` too, and `BADGES='NumPy'`.
- `files/requirements.txt`: as `research`.
- `files/app/plant.py`: `FirstOrder(gain, time_constant_s, delay_s=0.0)` with `reset(output=0.0)` and `step(control, dt_s)`, exact for a constant input between steps (`exp(-dt/T)`), the delay as whole steps; bad parameters are a `ValueError`.
- `files/app/loop.py`: `run(controller, plant, target, seconds, dt_s, disturbance=None, noise=0.0, seed=0)` returns a frozen dataclass of arrays `time_s`, `target`, `output`, `control`. `target` and `disturbance` are functions of time. A controller is any object with `reset()` and `step(target, measured, dt_s)`, a `float` in and out.
- `files/app/proportional.py`: `Proportional(gain, low, high)`, the smallest controller, the pattern for the others. `files/app/__main__.py`: runs an example and prints the final output and the error.
- `files/tests/`: the plant against its formula, the delay, the loop with a proportional controller against its known final error `1 / (1 + gain * plant gain)`, limits, the same seed.
- `files/docs/CONTROL.md`: to fill in: the plant and how it was measured or identified; the variables with units and ranges; actuator limits; sample time and why; requirements (overshoot, settling time, error, disturbances); what happens when the sensor or the link fails; the safe state.
- `files/README.md` and `agents.md`: the lines of `research`, and: a controller uses only arithmetic, `if` and its own few variables (no NumPy, no lists that grow, no clock) so that it can be copied to C for a board; the output is always inside its limits and the integral stops there; each controller is tried with
  noise, delay and a plant 30 % different from the one it was designed for; a not finite measurement gives the safe output; simulation is not proof: the first run on hardware is by a person, with low limits and a stop within reach.

**First tasks** in `tasks/`, with every section of the `research` ones, all signatures, formulas, values and test names written out:
- `base-pid` (medium, code): `app/pid.py`: parallel form, derivative on the measurement with a first order filter, anti-windup by clamping, a change from manual to automatic without a jump; tests against a sequence worked out by hand, the limits, the windup, no kick when the target jumps.
- `base-fuzzy` (medium, code): `app/fuzzy.py`: triangular and shoulder sets, zero order Sugeno inference with a table of rules on error and change of error (5 × 5, `NB NS ZE PS PB`, all 25 outputs written out), product as `and`, weighted mean; inputs out of range are saturated; tests: the degrees add up to 1, zero in gives zero
  out, the surface is odd, a hand calculation, continuity over a grid.
- `base-adaptive` (medium, code): `app/adaptive.py`: model reference adaptive control of a first order plant with the Lyapunov rule (`u = th1 * r - th2 * y`, `th1' = -gamma * e * r`, `th2' = gamma * e * y`, `e = y - ym`, for a plant gain of known positive sign), with limits for the parameters and a dead zone of the error; tests: it
  follows the reference model for a plant whose gain and time constant changed, the parameters stay inside their limits with noise, nothing adapts inside the dead zone.
- `base-compare` (medium, code, `Depends on: base-pid base-fuzzy base-adaptive`): `app/compare.py` and `python -m app compare --index I`: overshoot, settling time (2 %), IAE and control effort of each controller for plant `I` (gain and time constant within ±30 %, a seed), one line of JSON each, for `cfo farm --sweep`; `--summary FOLDER` gives the
  median and the worst case of each.

**Tests.** The gate runs `tests/test_templates.sh`, which makes a project from every template and runs its tests. While you work:
`CFO_TEST_NETWORK=1 sh tests/test_templates.sh control`. It must end with 0 failed and must not say "not run: the tests of control".

**Out of scope.** Every file outside `templates/projects/control/`. More dependencies, linters, Docker, CI files.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
