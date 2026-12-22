# Task `base-recorder`: readings go to a file, a line each

Size: small
Kind: code

**Context budget:** read `app/simulated.py` and `tests/test_simulated.py`, once each. Nothing else is needed.

**Rule.** A recording is a CSV that is right at every moment, also when the computer goes off.

**Code.** A new file, `app/recorder.py`: `class Recorder(folder, now=datetime.datetime.now)`:
- It makes the folder and the file `YYYY-MM-DD_HHMMSS.csv` when it is created; when that name exists, `-2`, `-3`… before `.csv` (open with `"x"`). `path` is its path.
- The first line is `time,ms,value`. `add(ms, value)` writes the time as `YYYY-MM-DDTHH:MM:SS.mmm`, the milliseconds, and the value in units with three decimals and a point (`-5` is `-0.005`), and flushes. No `float`: `divmod` of the absolute value.
- `stop()` closes it; twice is fine. `add` after `stop` is a `ValueError`.

**Tests.** `tests/test_recorder.py`, with `tmp_path` and a clock given by hand: `test_the_name_and_the_header`, `test_each_line_is_there_at_once` (read before `stop`), `test_three_decimals` (23750, -5, 0, 2147483647), `test_the_same_second_gets_another_name`, `test_stop_twice`, `test_add_after_stop`.

**Out of scope.** The button (task `base-panel`), other formats.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
