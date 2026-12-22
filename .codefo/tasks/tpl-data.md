# Task `tpl-data`: a project template for data analysis

Size: medium
Kind: code

**Context budget:** read `docs/TEMPLATES.md`, then every file under `templates/projects/cli/` (about 270 lines), once each. Do not read
`bin/cfo` nor `tests/`. The pattern to copy is `templates/projects/cli/`: same files, same style, same level of detail.

**Data that is the same in every template.** Files say `@NAME@` (the project), `@SLUG@` (the same in small letters with `-`), `@ITEM@` (one
word, the thing it keeps). `@ABOUT@` only in `README.md`. Never write a plural of `@ITEM@`. `QUESTIONS` is the line of `cli`, unchanged.
Nothing may depend on one server or system: it has to run on macOS and on any Linux, with only what `NEEDS` lists.

**Rule.** `cfo init --template data` gives a data project in Python with pandas: raw files stay as they came, each step is a function with tests, and
one command makes the report again from the raw data.

`README.md` starts with `# @NAME@` and `@ABOUT@`, as in the pattern: CodeFO puts its header, badges and footer. `BADGES='...'` in `template.conf` names the main libraries that
`NEEDS` does not have, such as `FastAPI, SQLite 3`; no badge for Python, C++ or CMake versions already in `NEEDS`.

**Files**, all in `templates/projects/data/`:
- `template.conf`: `TITLE='Data analysis: Python and pandas, from raw files to a report'`, `TEST='sh check.sh'`, `NEEDS='python3 3.9'`, `INCLUDE='pycheck notebooks'`, `NETWORK=1` with
  the comment `# Its tests download dependencies the first time.`, `IGNORE='data/raw/* !data/raw/README.md out/'`.
- `files/requirements.txt`: `pandas>=2,<3`, `pytest>=8,<9`, a line each.
- `files/check.sh` and an empty `files/conftest.py` come from the shared part `templates/parts/pycheck/`: read its `check.sh`, do not copy it.
- `files/data/raw/README.md`: raw files go here, never edited and never committed; a list to fill in with file, origin, date and licence.
- `files/app/__init__.py` (empty), `files/app/load.py`: `class DataError(Exception)` and `read_csv(path, columns)`: reads UTF-8 with
  `dtype=str` and `keep_default_na=False`, returns only `columns` in that order; `DataError` that names the file when it does not exist, and that names the
  columns when some are missing.
- `files/app/__main__.py`: `main(argv=None)` with `raw` (default `data/raw`) and `--out` (default `out`): prints `3 raw files in data/raw` (it counts the `*.csv`)
  and returns 0; a folder that does not exist: `@SLUG@: no folder X` to stderr and 1.
- `files/tests/test_load.py` and `files/tests/test_main.py`: a test for each behaviour above, files made in `tmp_path`, accents included.
- `files/README.md`: `sh check.sh`, then `.venv/bin/python -m app`.
- `agents.md`: the lines of `cli`, for this layout: one step is one file with pure functions (a DataFrame in, a new DataFrame out, the input is never
  changed); only `load.py` and `report.py` touch files; tests use small tables written in the test, never real data; real data never goes into git, tasks or
  reports. It has a `Tests: ` item with `sh check.sh` and one file: `sh check.sh tests/test_load.py`.

**First tasks** in `tasks/`, each with every section of the `cli` ones, all values and all test names written out. The table has the columns `date`
(`YYYY-MM-DD`), `group` (text) and `value` (decimal number with a point), one row for each `@ITEM@`:
- `base-clean` (medium, code): `app/clean.py`, `clean(raw)` returns `(good, rejected)`: texts trimmed, types converted; a row with a bad date, an empty group, or a value
  that is empty, not a number or not finite goes to `rejected` with its original texts and a column `reason` (`date`, `group` or `value`, the first that fails); exact duplicates are kept.
- `base-summary` (small, code): `app/summary.py`, `summarise(good)` returns by group, sorted by name: `group`, `count`, `total`, `mean`, `median`, `first_date`,
  `last_date`; an empty table gives an empty one with those columns.
- `base-report` (medium, code, `Depends on: base-clean base-summary`): `app/report.py`, `write_report(raw_dir, out_dir)` and `app/__main__.py` that uses it: reads every
  `*.csv` by name, writes `summary.csv`, `rejected.csv` and `report.md` (counts of files, good and rejected rows, the summary as a Markdown table written by
  hand, without `tabulate`); the same input gives the same bytes; no csv files is a `DataError`, one line and exit code 1.

**Tests.** The gate runs `tests/test_templates.sh`, which makes a project from every template and runs its tests. While you work:
`CFO_TEST_NETWORK=1 sh tests/test_templates.sh data`. It must end with 0 failed and must not say "not run: the tests of data".

**Out of scope.** Every file outside `templates/projects/data/`. More dependencies, linters, Docker, CI files.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
