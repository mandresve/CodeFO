# Task `tpl-openbci`: a project template for OpenBCI boards

Size: medium
Kind: code
Depends on: tpl-signals

**Context budget:** read `docs/TEMPLATES.md`, then every file under `templates/projects/signals/`, once each: that is the pattern to copy, with the same style
and level of detail, tasks included. Do not read `bin/cfo` nor `tests/`.

**Data that is the same in every template.** Files say `@NAME@` (the project) and `@SLUG@` (the same in small letters with `-`). `@ABOUT@` only in
`README.md`. It has to run on macOS and on any Linux, with only what `NEEDS` lists, also on a machine without a screen or a serial port.

**Rule.** `cfo init --template openbci` gives a project that records and processes signals of OpenBCI boards (Cyton, Cyton + Daisy, Ganglion) with BrainFlow, and works without a board, with BrainFlow's synthetic one. `check.sh`, `conftest.py` and the notebooks come from the shared parts: do not copy them.

`README.md` starts with `# @NAME@` and `@ABOUT@`, as in the pattern: CodeFO puts its header, badges and footer. `BADGES='...'` in `template.conf` names the main libraries that
`NEEDS` does not have, such as `FastAPI, SQLite 3`; no badge for Python, C++ or CMake versions already in `NEEDS`.

**Facts, checked with BrainFlow 5.24.0** (use them; do not look for others): `BoardIds.SYNTHETIC_BOARD` -1 (250 Hz, 16 EEG channels), `CYTON_BOARD` 0 (250 Hz, 8), `GANGLION_BOARD` 1 (200 Hz, 4), `CYTON_DAISY_BOARD` 2 (125 Hz, 16), `GANGLION_NATIVE_BOARD` 46 (200 Hz, 4, by the computer's Bluetooth). `BoardShim.get_board_descr(id)` returns a dict with
`sampling_rate`, `eeg_channels`, `emg_channels`, `accel_channels` (absent in some boards), `package_num_channel`, `timestamp_channel`, `marker_channel`: rates and rows always come from there, never written by hand. EEG data comes in microvolts. The life of a session: `BoardShim(id, BrainFlowInputParams())`, `prepare_session()`, `start_stream()`,
`get_board_data()` (channels × samples, and empties the buffer), `insert_marker(value)` (never 0), `stop_stream()`, `release_session()`. Boards with a dongle need `params.serial_port`.

**Files**, all in `templates/projects/openbci/`:
- `template.conf`: `TITLE='OpenBCI: record and process EEG, EMG and ECG with Cyton and Ganglion'`, the rest as `signals`, `INCLUDE` and `SKILLS` too, and `BADGES='BrainFlow 5, OpenBCI'`.
- `files/requirements.txt`: the lines of `signals` and `brainflow>=5.12,<6`.
- `files/app/recording.py` and its tests: those of `signals`, byte for byte.
- `files/app/boards.py`: `BOARDS`, a dict from `synthetic`, `cyton`, `cyton-daisy`, `ganglion`, `ganglion-native` to its id; `describe(name)` returns a frozen dataclass with the rate, the rows of EEG, accelerometer (maybe empty), package number, time and marker. It is the only file with the numbers of the boards.
- `files/app/session.py`: `Session(name, serial_port=None)`, a context manager that always stops and releases, also after an error; `read()` returns the new samples as an array; `mark(value)` (0 is a `ValueError`). A board that does not answer is a `BoardError` whose message says what to check: the switch, the battery, the port.
- `files/app/__main__.py`: `python -m app --board synthetic --seconds 2` prints `synthetic: 16 channels at 250 Hz, 2.0 s, 0 lost packages`.
- `files/tests/`: `boards.py` against the table above; `session.py` with the synthetic board, one second at most; tests that need BrainFlow's library are skipped with its reason where it cannot be loaded.
- `files/docs/STUDY.md` as in `signals`, and `files/docs/MONTAGE.md`: to fill in: the board, the reference and ground, the electrodes with their 10-20 positions or muscle, the channel of each, gains, impedances and their limit. In bold: the person is only connected to a board that runs on batteries, never to a computer or an instrument on mains power.
- `files/README.md`: `sh check.sh`; the program without a board; the port of the dongle on macOS (`/dev/cu.usbserial-*`) and Linux (`/dev/ttyUSB0`, group `dialout`); that the OpenBCI GUI must be closed.
- `agents.md`: the lines of `signals`, and: only `session.py` imports `BoardShim`; tests use the synthetic board and never a real one; a gap in the package number is lost data and is marked, never hidden; markers go through `mark`; raw data is saved before any filter.

**First tasks** in `tasks/`, with every section of the `signals` ones, all signatures, values and test names written out:
- `base-filter` and `base-windows`: those of `signals`, byte for byte.
- `base-packages` (small, code): `app/packages.py`: `lost(numbers, modulo)` returns how many packages are missing and where, for a counter that starts again (256 for `cyton`, and any other modulo), with repeated and first values; exact sequences in the tests.
- `base-record` (medium, code, `Depends on: base-packages`): `python -m app record --board NAME --subject S01 --seconds N`: writes `data/raw/S01/<date>_<time>.csv` (time, each channel in microvolts, marker) and a `.json` with the board, rate, channels, units, versions and lost packages; saved every second through the same open file, so an interruption loses at most one second; `Ctrl-C` ends it well;
  a subject code that is not a letter and 2 or 3 digits is refused; loads back as a `Recording`.
- `base-quality` (medium, code): `app/quality.py`: for each channel and window: flat (standard deviation under 0.5 µV), saturated (at least 1 % of samples at the limit, given), and share of power within 1 Hz of the mains frequency (50 or 60, given) by Welch; synthetic signals with known answers.

**Tests.** The gate runs `tests/test_templates.sh`, which makes a project from every template and runs its tests. While you work:
`CFO_TEST_NETWORK=1 sh tests/test_templates.sh openbci`. It must end with 0 failed and must not say "not run: the tests of openbci".

**Out of scope.** Every file outside `templates/projects/openbci/`. More dependencies, linters, Docker, CI files.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
