# Task `base-filter`: keep the band that matters, and say what it costs

Size: medium
Kind: code

**Context budget:** read `app/recording.py` and `tests/test_recording.py`, once each.

**Code.** A new file, `app/filters.py`; each function returns a new `Recording` with the same subject, rate, channels and units:
- `bandpass(recording, low_hz, high_hz, order=4, causal=False)`: `scipy.signal.butter(order, ..., output="sos")`.
- `notch(recording, freq_hz, q=30, causal=False)`: `iirnotch` turned into `sos` with `tf2sos`.

**Rule.** Along the samples: `sosfiltfilt` when it is not causal; `sosfilt` from rest when it is. `ValueError` for: frequencies that are not `0 < low < high < rate / 2`; a signal with NaN (it says how many and in which channels); one too short for `sosfiltfilt` (it says how many samples it needs).

**Tests.** `tests/test_filters.py`, sines of 20 s at 250 Hz, the first and last second left out: `test_a_sine_inside_keeps_its_amplitude` (10 Hz in 1 to 40 Hz: within 5 %), `test_sines_a_decade_outside_lose_95_percent` (0.1 Hz; and 100 Hz in 1 to 10 Hz), `test_the_notch_takes_only_its_frequency` (50 Hz under 5 %, 40 Hz within 5 %),
`test_no_shift_when_it_is_not_causal` (the peak of one Gaussian pulse of 0.02 s moves at most one sample), `test_a_causal_one_does_not_see_the_future` (change the second half: the first is the same), `test_what_is_refused_says_why`, `test_the_original_is_not_changed`.

**Out of scope.** Filling lost samples, other families of filters, live processing.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
