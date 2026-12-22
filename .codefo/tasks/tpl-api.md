# Task `tpl-api`: a project template for web APIs

Size: medium
Kind: code

**Context budget:** read `docs/TEMPLATES.md`, then every file under `templates/projects/cli/` (about 270 lines), once each. Do not read
`bin/cfo` nor `tests/`. The pattern to copy is `templates/projects/cli/`: same files, same style, same level of detail.

**Data that is the same in every template.** Files say `@NAME@` (the project), `@SLUG@` (the same in small letters with `-`), `@ITEM@` (one
word, the thing it keeps). `@ABOUT@` only in `README.md`. Never write a plural of `@ITEM@`. `QUESTIONS` is the line of `cli`, unchanged.
Nothing may depend on one server or system: it has to run on macOS and on any Linux, with only what `NEEDS` lists.

**Rule.** `cfo init --template api` gives a small web API in Python with FastAPI and SQLite (`sqlite3` of the standard library, no ORM) that
answers `GET /health` and has passing tests.

**Files**, all in `templates/projects/api/`:
- `template.conf`: `TITLE='Web API: Python, FastAPI and SQLite'`, `TEST='sh check.sh'`, `NEEDS='python3 3.9'`, `NETWORK=1` with the comment
  `# Its tests download dependencies the first time.`, `IGNORE='*.db'`.
- `files/requirements.txt`: `fastapi>=0.110,<1`, `uvicorn>=0.27,<1`, `httpx>=0.27,<1`, `pytest>=8,<9`, a line each.
- `files/check.sh` (`#!/bin/sh`, `set -e`, `cd "$(dirname "$0")"`): the Python is `${PYTHON:-python3}`. When `.venv/ok` is missing or older than
`requirements.txt` (`[ requirements.txt -nt .venv/ok ]`), it runs `rm -rf .venv`, makes `.venv` with `-m venv`, or with `uv venv --seed .venv` if that fails and
`uv` exists, else ends with exit 1 and `check.sh: this Python cannot make environments (Debian, Ubuntu: apt install python3-venv)`; then
`.venv/bin/python -m pip install -q --disable-pip-version-check -r requirements.txt` and `touch .venv/ok`. Last: `exec .venv/bin/python -m pytest -q "$@"`.
- `files/app/__init__.py` (empty), `files/app/main.py`: `create_app(db_path=None)` returns a `FastAPI(title="@NAME@")`; the path is `db_path`, or the
  variable `APP_DB`, or `app.db`; it is kept in `app.state.db_path`. `GET /health` returns `{"status": "ok"}`. At module level `app = create_app()`.
  Nothing is opened or created at import. Valid for Python 3.9: `Optional[str]`, never `str | None`.
- `files/tests/test_health.py` with a `client` from `files/tests/conftest.py` (a fixture: `TestClient(create_app(str(tmp_path / "test.db")))`):
  `test_health`, `test_unknown_path_is_404`, `test_importing_creates_no_file`. An empty `files/conftest.py` puts the project on the path.
- `files/README.md`: `sh check.sh`, then `.venv/bin/python -m uvicorn app.main:app --reload`, and that `/docs` shows the API.
- `agents.md`: the lines of `cli`, for this layout: `app/main.py` only builds the app; a resource is one file, `app/<resource>.py`, with a
  `router`; SQL only in `app/store.py`, always with `?`; tests use `client`, never a real database. It has a `Tests: ` item with `sh check.sh`
  and one file: `sh check.sh tests/test_health.py`.

**First tasks** in `tasks/`, each with every section of the `cli` ones, all values and all test names written out:
- `base-store` (medium, code): `app/store.py`, class `Store(path)` on a table `item` (`id INTEGER PRIMARY KEY AUTOINCREMENT`, `name TEXT NOT NULL`,
  `created_at TEXT NOT NULL` in UTC, ISO 8601 with seconds), methods `all`, `get`, `add`, `rename`, `remove`; one connection for each call, closed
  at the end; names trimmed, 1–200 characters, else `ValueError`; an id that does not exist gives `None` (`get`, `rename`) or `False` (`remove`).
- `base-errors` (small, code): `app/errors.py`, `install(app)`, called in `create_app`: every error is `{"error": {"code": "not_found", "message": "..."}}`;
  codes: 404 `not_found`, 405 `method_not_allowed`, 422 `invalid` (the message names the first wrong field), any other exception 500 `internal` with the
  message `internal error` and the traceback only in the log.
- `base-routes` (medium, code, `Depends on: base-store base-errors`): `app/items.py`, a router at `/@ITEM@`: `GET` list, `POST` 201, `GET /{id}`,
  `PATCH /{id}` (name), `DELETE /{id}` 204; 404 and 422 as in `base-errors`.

**Tests.** The gate runs `tests/test_templates.sh`, which makes a project from every template and runs its tests. While you work:
`CFO_TEST_NETWORK=1 sh tests/test_templates.sh api`. It must end with 0 failed and must not say "not run: the tests of api".

**Out of scope.** Every file outside `templates/projects/api/`. More dependencies, linters, Docker, CI files.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
