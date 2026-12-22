# Task `tpl-webhmi`: a project template for control panels for hardware in the browser

Size: medium
Kind: code
Depends on: tpl-hmi

**Context budget:** read `docs/TEMPLATES.md`, then every file under `templates/projects/hmi/`, once each: that is the pattern to copy, with the same style
and level of detail, tasks included. Read also `files/app/main.py`, `files/tests/` and `agents.md` of `templates/projects/api/`. Do not read `bin/cfo` nor `tests/`.

**Data that is the same in every template.** Files say `@NAME@` (the project) and `@SLUG@` (the same in small letters with `-`). `@ABOUT@` only in
`README.md`. It has to run on macOS and on any Linux, with only what `NEEDS` lists, also on a machine without a screen or a serial port.

`docs/DESIGN.md` and the rules for screens come from the shared part `ui` (`templates/parts/ui/`): do not repeat them.

**Rule.** `cfo init --template webhmi` gives the panel of `hmi` as a web application: FastAPI on the computer that has the board, and a page without a build. It works with a simulated board.

`README.md` starts with `# @NAME@` and `@ABOUT@`, as in the pattern: CodeFO puts its header, badges and footer. `BADGES='...'` in `template.conf` names the main libraries that
`NEEDS` does not have, such as `FastAPI, SQLite 3`; no badge for Python, C++ or CMake versions already in `NEEDS`.

**Files**, all in `templates/projects/webhmi/`; `docs/PROTOCOL.md` comes from the shared part `serial`: do not copy it. `check.sh` and `conftest.py` come from the shared part `pycheck`: do not copy them. Python 3.9: `Optional[str]`, never `str | None`.
- `template.conf`: `TITLE='Control panel in the browser: FastAPI, live data from a board by serial'`, the rest as `hmi`, `INCLUDE` and `TOOLS` too.
- `files/requirements.txt`: `fastapi>=0.110,<1`, `uvicorn[standard]>=0.27,<1`, `httpx>=0.27,<1`, `pyserial>=3.5,<4`, `pytest>=8,<9`.
- `files/app/checksum.py`, `files/app/simulated.py` and their tests: those of `hmi`, byte for byte.
- `files/app/main.py`: `create_app(board=None)` (a `SimulatedBoard` when `None`); `GET /health`; `GET /api/latest` returns the last `{"ms": 1500, "value": 23750}` or `null` for both; serves `public/` at `/`.
- `files/public/index.html`, `style.css`, `main.js`: the last value as large text, asked for every 500 ms, light and dark, and `no connection` in words when the request fails.
- `files/tests/test_main.py`: `test_health`, `test_latest` (a clock given by hand), `test_the_page_is_served`.
- `files/README.md`: `sh check.sh`, `.venv/bin/python -m uvicorn app.main:app`, and why it listens only on this computer: whoever reaches it can move the hardware, so opening it to a network needs a password first.
- `agents.md`: as in `hmi`, for this layout; no JavaScript libraries nor files from other servers; `textContent`, never `innerHTML`; one task owns the board and every client reads from it.

**First tasks**: `base-protocol`, `base-recorder` and `base-link` are those of `hmi`, byte for byte. And, with every section, all values, texts and test names written out:
- `base-live` (medium, code, `Depends on: base-link`): `app/hub.py` and `WS /api/live`: one task reads the board every 50 ms and sends each reading to every client as JSON; a slow client loses old readings (at most 100 waiting) and never holds up the others;
  `POST /api/target {"value": 25000}` answers 200, or 409 with the reason of the board, or 504 after 1 second of silence; requests with another `Origin` are refused.
- `base-panel` (medium, ui, `Depends on: base-live base-recorder`): the page draws the last 60 seconds on a `canvas`, sets the target, records, connects again by itself, and shows readings older than 1 second as old.

**Tests.** The gate runs `tests/test_templates.sh`, which makes a project from every template and runs its tests. While you work:
`CFO_TEST_NETWORK=1 sh tests/test_templates.sh webhmi`. It must end with 0 failed and must not say "not run: the tests of webhmi".

**Out of scope.** Every file outside `templates/projects/webhmi/`. More dependencies, linters, Docker, CI files.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
