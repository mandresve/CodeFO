# Task `tpl-hmi`: a project template for desktop control panels for hardware (HMI over serial)

Size: medium
Kind: code
Depends on: tpl-api

**Context budget:** read `docs/TEMPLATES.md`, then every file under `templates/projects/api/`, once each: that is the pattern to copy, with the same style
and level of detail, tasks included. Read also `templates/parts/serial/files/docs/PROTOCOL.md`. Do not read `bin/cfo` nor `tests/`.

**Data that is the same in every template.** Files say `@NAME@` (the project) and `@SLUG@` (the same in small letters with `-`). `@ABOUT@` only in
`README.md`. It has to run on macOS and on any Linux, with only what `NEEDS` lists, also on a machine without a screen or a serial port.

`docs/DESIGN.md` and the rules for screens come from the shared part `ui` (`templates/parts/ui/`): do not repeat them.

**Rule.** `cfo init --template hmi` gives a desktop panel in Python with PySide6 (Qt) that shows the readings of a board and sends it orders. It works without a board, with a simulated one, and its tests without a screen.

`README.md` starts with `# @NAME@` and `@ABOUT@`, as in the pattern: CodeFO puts its header, badges and footer. `BADGES='...'` in `template.conf` names the main libraries that
`NEEDS` does not have, such as `FastAPI, SQLite 3`; no badge for Python, C++ or CMake versions already in `NEEDS`.

**Files**, all in `templates/projects/hmi/`; `docs/PROTOCOL.md` comes from the shared part `serial`: do not copy it. `check.sh` and `conftest.py` come from the shared part `pycheck`: do not copy them. Python 3.9: `Optional[str]`, never `str | None`.
- `template.conf`: `TITLE='Desktop control panel (HMI): Python and Qt, talks to a board by serial'`, `TEST='sh check.sh'`, `NEEDS='python3 3.9'`, `INCLUDE='pycheck serial ui'`, `TOOLS='frontend-design'`, `NETWORK=1` with the comment. No `QUESTIONS`.
- `files/requirements.txt`: `PySide6-Essentials>=6.5,<7`, `pyqtgraph>=0.13,<1`, `pyserial>=3.5,<4`, `pytest>=8,<9`.
- `files/app/checksum.py`: `checksum(body)` returns the two digits, `with_sum(body)` returns `BODY*HH`.
- `files/app/simulated.py`: `SimulatedBoard(clock=time.monotonic)` with `read_lines()` (the `T` lines due since the last call, one every 100 ms; the value goes a tenth of the way to the target each time, from 20000), `write_line(line)` (answers
  `S` between 0 and 100000 and `P`, else `E,range` or `E,format`) and `close()`. The real link will have the same three methods.
- `files/app/window.py`: `MainWindow(board)`: the last value as large text and a `pyqtgraph` plot of the last 60 seconds, read by a `QTimer` every 50 ms. `files/app/__main__.py`: for now always the simulated board; the title says `simulated`.
- `files/tests/`: `test_checksum.py` (the examples of the protocol), `test_simulated.py` (a clock given by hand), `test_window.py`: `QT_QPA_PLATFORM=offscreen` before importing Qt, and the whole file is skipped
  with its reason when Qt cannot be loaded (`pytest.importorskip("PySide6.QtWidgets", exc_type=ImportError)`).
- `files/README.md`: `sh check.sh`, `.venv/bin/python -m app`; on Linux the port needs the group `dialout`; the `firmware` template speaks the same protocol.
- `agents.md`: only `window.py` and `__main__.py` import Qt; only `link.py` imports `serial`; the window never waits for the port; values stay in thousandths as `int` until they are drawn; tests never open a real port. It has a `Tests: ` item with `sh check.sh`
  and one file.

**First tasks** in `tasks/`, with every section of the `api` ones, all signatures, values, texts and test names written out:
- `base-protocol` (small, code): `app/protocol.py`: `parse(line)` returns `Reading(ms, value)`, `Done(letter)`, `Refused(reason)` or `None`; `order_target(value)`, `order_alive()`. Every rule of `docs/PROTOCOL.md`, the extremes of 32 bits included.
- `base-recorder` (small, code): `app/recorder.py`: `Recorder(folder, now)` writes `YYYY-MM-DD_HHMMSS.csv` with `time,ms,value` (value with three decimals), a line each time, flushed; a name that exists gets `-2`; `stop()` twice is fine.
- `base-link` (medium, code, `Depends on: base-protocol`): `app/link.py`: `SerialLink(port, open_port=serial.Serial)` with the three methods of the simulated board: a thread that reads, sends `P` each second, opens again after 1 second when the cable comes
  out, and drops bad lines; `state()` is `connected`, `connecting` or `closed`; tests with a fake port. `ports()` lists them.
- `base-panel` (medium, ui, `Depends on: base-link base-recorder`): in `app/window.py`: choose a port or `Simulated`, connect, a target with its button and the answer of the board, `Record`, and the state in words, not only in colour; readings older
  than 1 second are shown as old.

**Tests.** The gate runs `tests/test_templates.sh`, which makes a project from every template and runs its tests. While you work:
`CFO_TEST_NETWORK=1 sh tests/test_templates.sh hmi`. It must end with 0 failed and must not say "not run: the tests of hmi".

**Out of scope.** Every file outside `templates/projects/hmi/`. More dependencies, linters, Docker, CI files.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
