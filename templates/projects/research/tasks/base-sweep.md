# Task `base-sweep`: every run of a study, each one once

Size: medium
Kind: code

**Context budget:** read `app/__main__.py`, `app/model.py`, `studies/example.json` and `tests/test_main.py`, once each.

**Rule.** A study is a list of runs in a fixed order, so any machine can do any part of it: `cfo farm --sweep 60 -- '.venv/bin/python -m app sweep example --index {i}'`.

**Data.** `studies/example.json`: `{"params": {"steps": 1000}, "grid": {"drift": [0.0, 0.1]}, "seeds": 30}`. `grid` (each name with its values) and `seeds` (1 by default) are optional. `run` goes on working.

**Code.**
- `app/sweep.py`: `class StudyError(ValueError)`; `runs(study)` returns a list of `(params, seed)`: names of the grid sorted, the last one changes fastest, and for each point the seeds from 0. An unknown key, an empty list of values, a name both in `params` and `grid`, or `seeds` that is not a whole
  number over 0 is a `StudyError` that names it.
- `run_one(name, study, index, out)` writes `out/<name>/run-00007.json` with `index`, `params`, `seed`, `result` and `versions` (Python, NumPy), through a temporary file in the same folder and `os.replace`. One that is there with the same `params` and `seed` is not run again (returns `False`); with others it is
  a `StudyError`: the study changed, and its old results have to be moved away.
- In `app/__main__.py`: `sweep STUDY` with exactly one of `--index I`, `--all` or `--count`, and `--out out`. `--all` prints `60 runs, 58 new`. An index out of range is one line and exit code 1.

**Tests.** `tests/test_sweep.py`: `test_the_order_is_fixed` (two names of two values and two seeds: the eight, by hand), `test_a_study_without_a_grid`, `test_bad_studies`, `test_a_run_is_written_once` (the time of the file does not change), `test_a_study_that_changed_is_an_error`, `test_all_and_index_write_the_same_bytes`,
`test_count`, `test_an_index_out_of_range`.

**Out of scope.** Running in parallel (the farm does), the analysis.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
