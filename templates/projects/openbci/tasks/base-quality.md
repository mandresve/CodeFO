# Task `base-quality`: which channels can be trusted

Size: medium
Kind: code

**Context budget:** read `app/recording.py` and `tests/test_recording.py`, once each.

**Rule.** For each channel, before the electrodes are blamed for a bad result.

**Code.** A new file, `app/quality.py`: `quality(recording, mains_hz, limit)` returns a list, one for each channel, of a frozen dataclass `Quality`: `channel`, `lost` (share of NaN), `flat`, `saturated`, `mains`, `good`.
- `mains_hz` is 50 or 60, else a `ValueError`. `limit` is the largest value the board can give, in the unit of the signal. The rate must be over twice `mains_hz + 1`, else a `ValueError`.
- `flat`: a standard deviation under 0.5 µV (the unit must be `uV`, else a `ValueError`). `saturated`: at least 1 % of the samples at 99.9 % of `limit` or more, either sign.
- `mains`: the share of the power within 1 Hz of `mains_hz`, of all the power over 0.5 Hz, by `scipy.signal.welch` with windows of 2 s, on the longest part without NaN; `None` when that is under 2 s or has no power.
- `good`: not flat, not saturated, `lost` under 5 % and `mains` a number under 0.5.

**Tests.** `tests/test_quality.py`, signals made in the test, 10 s at 250 Hz: `test_a_good_channel` (noise of 10 µV), `test_a_flat_one`, `test_a_saturated_one`, `test_mains` (a sine of 50 Hz of 100 µV over noise of 10 µV: over 0.9; and with `mains_hz` 60, under 0.1), `test_half_and_half` (a sine at the mains and one at 10 Hz, equal: 0.5 within 0.02), `test_lost_samples`, `test_what_is_refused`.

**Out of scope.** Impedance (it needs the board), repairing channels.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
