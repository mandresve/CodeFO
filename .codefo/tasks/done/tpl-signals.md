# Task `tpl-signals`: a project template for biomedical and biomechanical signals

Size: medium
Kind: code
Depends on: tpl-ai

**Context budget:** read `docs/TEMPLATES.md`, then every file under `templates/projects/ai/`, once each: that is the pattern to copy, with the same style
and level of detail, tasks included. Do not read `bin/cfo` nor `tests/`.

**Data that is the same in every template.** Files say `@NAME@` (the project) and `@SLUG@` (the same in small letters with `-`). `@ABOUT@` only in
`README.md`. It has to run on macOS and on any Linux, with only what `NEEDS` lists. `check.sh`, `conftest.py` and the notebooks come from the shared
parts `pycheck` and `notebooks`: do not copy them. Python 3.9: `Optional[str]`, never `str | None`.

**Rule.** `cfo init --template signals` gives a project to develop and validate algorithms on signals of people (ECG, EMG, EEG, IMU, force plates),
where a result holds for a new person and no data of anybody reaches git.

`README.md` starts with `# @NAME@` and `@ABOUT@`, as in the pattern: CodeFO puts its header, badges and footer. `BADGES='...'` in `template.conf` names the main libraries that
`NEEDS` does not have, such as `FastAPI, SQLite 3`; no badge for Python, C++ or CMake versions already in `NEEDS`.

**Files**, all in `templates/projects/signals/`:
- `template.conf`: `TITLE='Biomedical and biomechanical signals: algorithms validated by subject'`, the rest as `ai`, `INCLUDE` too, and this line as it is:
  `SKILLS='K-Dense-AI/scientific-agent-skills@e4e38c16181e688f379e7fbe287a9fae882b447d:skills/neurokit2'`.
- `files/requirements.txt`: `numpy>=1.26,<3`, `scipy>=1.11,<2`, `scikit-learn>=1.4,<2`, `matplotlib>=3.8,<4`, `pytest>=8,<9`.
- `files/app/recording.py`: `Recording`, a frozen dataclass: `subject` (a code such as `S01`), `signal` (samples × channels, `float64`), `rate_hz`, `channels` (names), `units` (one for each channel). It refuses, with a `ValueError`
  that names the problem: another number of dimensions, names or units that do not match the channels, a rate that is not over 0, repeated names. NaN is allowed: it means a lost sample. `duration_s` is a property.
- `files/app/synthetic.py`: `pulses(subject, seed, rate_hz=250.0, seconds=10.0, bpm=60.0, noise=0.05)` returns a `Recording` with one channel in `mV`, and the exact sample of each peak: Gaussian pulses of 0.02 s standard deviation, the first at 0.5 s, plus noise.
- `files/app/__main__.py`: prints `S01: 10.0 s, 1 channel at 250 Hz, 10 peaks` for a synthetic one.
- `files/tests/`: every refusal; the peaks are where the function says without noise; the same seed gives the same signal; the program.
- `files/data/raw/README.md`: as in `ai`, and: only data without names or dates of birth, with codes; the key between codes and people is never on this computer's project folder; the approval of the ethics committee and what the consent allows.
- `files/docs/STUDY.md`: to fill in, in this order: question and intended use; reference (who or what says the right answer); subjects, inclusion and how many; acquisition (device, rate, channels, units, placement); processing, with each parameter and its reason;
  validation decided before seeing results; results with their uncertainty by subject; limits. One line says that it is research and not a medical device.
- `files/README.md` and `agents.md`: the lines of `ai`, and: rates, units and channels travel with the signal in a `Recording`, never apart; names carry the unit (`cutoff_hz`, `window_s`); a filter that looks at the future (`filtfilt`, `sosfiltfilt`) is for offline analysis only, and what will run live
  uses a causal one, with its delay measured; filters as `sos`; split by subject, never by window; thresholds, scaling and choice of features are learned only from training subjects; every algorithm is tested first on a synthetic signal with a known answer; a lost sample is never filled in
  silence; no data of a person in tests, tasks, reports or logs; skills made by others (`.claude/skills/*/SOURCE`) help with the method, but adding a citation, an author or a text of theirs to a document is only for the user to decide.

**First tasks** in `tasks/`, with every section of the `ai` ones, all signatures, values and test names written out:
- `base-filter` (medium, code): `app/filters.py`: `bandpass(recording, low_hz, high_hz, order=4, causal=False)` and `notch(recording, freq_hz, q=30, causal=False)` return a new `Recording`; `butter(..., output="sos")`; frequencies out of 0 to half the rate are a `ValueError`; a signal with NaN is a `ValueError` that says how many;
  tests with sines: the one inside keeps its amplitude within 5 %, the ones a decade outside lose 95 % (edges of 1 s left out); no shift when it is not causal; a causal one does not change its past when the future changes.
- `base-windows` (small, code): `app/windows.py`: `windows(recording, window_s, step_s)` returns the windows, the time of each start, and which have lost samples; the last incomplete one is left out; lengths that are not a whole number of samples are rounded, and one under 2 samples is a `ValueError`.
- `base-detect` (medium, code): `app/events.py`: `match(found, reference, tolerance_s, rate_hz)` pairs events one to one, in order of closeness, and returns hits, misses, extra ones, sensitivity, precision, F1 and the mean and standard deviation of the time error in ms; nothing to divide gives `None`, never 0 nor 1.
- `base-validate` (medium, code, `Depends on: base-windows base-detect`): `app/validate.py`: `by_subject(recordings, fit, score)`: leaves one subject out each time, `fit` never receives it (a test proves it), returns the score of each subject, mean, standard deviation and the 95 % interval of the mean by bootstrap over subjects
  (1000 draws, a seed); fewer than 3 subjects is a `ValueError`; also `bland_altman(a, b)`: bias, limits of agreement (bias ± 1.96 standard deviations, n - 1) for one pair of measures for each subject.

**Tests.** The gate runs `tests/test_templates.sh`, which makes a project from every template and runs its tests. While you work:
`CFO_TEST_NETWORK=1 sh tests/test_templates.sh signals`. It must end with 0 failed and must not say "not run: the tests of signals".

**Out of scope.** Every file outside `templates/projects/signals/`. Reading EDF, WFDB or C3D files, deep learning, more dependencies.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
