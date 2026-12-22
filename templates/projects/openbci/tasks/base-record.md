# Task `base-record`: a recording that is never lost

Size: medium
Kind: code
Depends on: base-packages

**Context budget:** read `app/__main__.py`, `app/session.py`, `app/boards.py`, `app/recording.py`, `app/packages.py` and `tests/test_session.py`, once each.

**Rule.** `python -m app record --board NAME [--port P] --subject S01 --seconds N` writes the raw signal while it comes. Whatever happens, at most one second is lost.

**Data.** In `data/raw/S01/`: `2026-01-02_101500.csv` with `time_s,package,<ch1>,…,marker` (names `ch1`, `ch2`…, microvolts, `repr` of each number, the time from the first sample) and, with the same name, `.json`: `subject`, `board`, `rate_hz`, `channels`, `units`, `started`, `seconds`, `samples`, `lost`, `complete`,
`versions` (Python, BrainFlow).

**Code.**
- `app/record.py`: `record(session, folder, subject, seconds, now, sleep)` reads each second and writes and flushes to the same open file. The `.json` is written at the start with `complete: false`, and again at the end through `os.replace`. `Ctrl-C` ends it well, with what there is. A file that exists is never written over: it is an error.
- `load(path)` returns a `Recording`, with NaN in every channel for the samples that `gaps` says were lost, so the time is right.
- The subject is a letter and 2 or 3 digits, else it is refused with `the subject is a code such as S01, never a name`.
- In `app/__main__.py`: the command `record`; without a command it goes on as now. It prints `S01: 60.0 s, 0 lost: data/raw/S01/2026-01-02_101500.csv`.

**Tests.** `tests/test_record.py`, with a fake session: `test_what_is_written_can_be_loaded`, `test_each_second_is_on_disk` (read it from `sleep`), `test_ctrl_c_ends_it_well`, `test_lost_samples_are_nan`, `test_names_are_refused`, `test_a_file_that_exists_stays`; and one with the synthetic board, 1 second.

**Out of scope.** Filters, showing the signal, other formats.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
