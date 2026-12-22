# Task `base-compare`: which one is better, over many plants

Size: medium
Kind: code
Depends on: base-pid base-fuzzy base-adaptive

**Context budget:** read `app/__main__.py`, `app/loop.py`, `app/plant.py`, `tests/test_main.py`, and the constructors in `app/pid.py`, `app/fuzzy.py` and `app/adaptive.py`, once each.

**Rule.** Each controller, with parameters chosen once for the nominal plant `FirstOrder(1, 1, 0.1)`, is tried on many plants near it: `cfo farm --sweep 200 -- '.venv/bin/python -m app compare --index {i} > "$WORK/run-{i}.json"'`.

**Code.**
- `app/compare.py`: `measures(run)` returns a dict: `overshoot` (percent of the target, 0 at least), `settling_s` (from when the error stays within 2 % of the target, `None` if never), `iae` (sum of the absolute error × the step), `effort` (sum of the absolute changes of the control).
- `plant(index)`: number 0 is the nominal one; the others have gain and time constant in ±30 %, from `default_rng(index)`. `CONTROLLERS`: a dict from `pid`, `fuzzy` and `adaptive` to a function that makes it; their parameters are here and nowhere else.
- `compare(index)`: each controller for 60 s, target 1, noise 0.01 with the seed `index`, `dt_s` 0.01.
- In `app/__main__.py`: `compare --index I` prints one line of JSON, `{"index": 0, "gain": 1.0, "time_constant_s": 1.0, "pid": {...}, ...}`; `compare --summary FOLDER` reads every `run-*.json` there and prints a table: for each controller and measure, the median and the worst (`never` when one did not settle).
  Without a command it goes on printing the example.

**Tests.** `tests/test_compare.py`: `test_measures_by_hand` (a run written in the test), `test_one_that_never_settles`, `test_plants_are_near_and_repeat`, `test_one_line_of_json`, `test_the_summary_by_hand`, `test_an_empty_folder_exits_with_1`.

**Out of scope.** Searching parameters, figures, saying which one wins: the user decides with the table.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
