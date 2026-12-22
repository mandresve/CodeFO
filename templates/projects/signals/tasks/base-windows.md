# Task `base-windows`: a signal in pieces that know where they come from

Size: small
Kind: code

**Context budget:** read `app/recording.py` and `tests/test_recording.py`, once each.

**Code.** A new file, `app/windows.py`: `windows(recording, window_s, step_s)` returns a frozen dataclass `Windows`:
- `data` (windows × samples × channels), `start_s` (the time of the first sample of each), `lost` (`True` for the ones with a NaN), `subject`.

**Rule.** Lengths are rounded to whole samples. The last window, if it is not whole, is left out; a signal shorter than one window gives none, with the right shapes. A window under 2 samples or a step under 1 is a `ValueError` that says how many samples it is. `data` is a copy: changing it does not change the recording.

**Tests.** `tests/test_windows.py`: `test_windows_by_hand` (10 samples at 10 Hz, 0.4 s each 0.3 s: starts 0, 0.3, 0.6), `test_the_last_one_is_left_out`, `test_lost_samples_are_marked`, `test_a_short_signal_gives_none`, `test_lengths_are_rounded`, `test_too_short_is_refused`, `test_it_is_a_copy`.

**Out of scope.** Features, tapers (Hann and others).

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
