# Task `tpl-ai`: a project template for machine learning

Size: medium
Kind: code
Depends on: tpl-data

**Context budget:** read `docs/TEMPLATES.md`, then every file under `templates/projects/data/`, once each: that is the pattern to copy, with the same style
and level of detail, tasks included. Do not read `bin/cfo` nor `tests/`.

**Data that is the same in every template.** Files say `@NAME@` (the project) and `@SLUG@` (the same in small letters with `-`). `@ABOUT@` only in
`README.md`. It has to run on macOS and on any Linux, with only what `NEEDS` lists, also on a machine without a screen or a serial port.

**Rule.** `cfo init --template ai` gives a machine learning project with scikit-learn where a result can be repeated and is always compared with a simple baseline.

`README.md` starts with `# @NAME@` and `@ABOUT@`, as in the pattern: CodeFO puts its header, badges and footer. `BADGES='...'` in `template.conf` names the main libraries that
`NEEDS` does not have, such as `FastAPI, SQLite 3`; no badge for Python, C++ or CMake versions already in `NEEDS`.

**Files**, all in `templates/projects/ai/`; `check.sh` and `conftest.py` come from the shared part `pycheck`: do not copy them. Python 3.9: `Optional[str]`, never `str | None`.
- `template.conf`: `TITLE='Machine learning: Python and scikit-learn, repeatable and against a baseline'`, `TEST='sh check.sh'`, `NEEDS='python3 3.9'`, `INCLUDE='pycheck notebooks'`, `NETWORK=1` with the comment, `IGNORE='data/raw/* !data/raw/README.md out/'`. No `QUESTIONS`.
- `files/requirements.txt`: `scikit-learn>=1.4,<2`, `numpy>=1.26,<3`, `pytest>=8,<9`. `files/data/raw/README.md` as in `data`.
- `files/app/data.py`: `Dataset` (a frozen dataclass: `x`, `y`, `groups`) and `example(seed)`: 300 rows, 4 columns, 2 classes, 30 groups of 10 rows, made with `numpy.random.default_rng(seed)`; the class depends on the first two columns with noise.
- `files/app/baseline.py`: `MostFrequent` with `fit(x, y)` and `predict(x)`. `files/app/__main__.py`: `--seed` (0): prints `300 rows, 4 columns, baseline accuracy 0.52` (its real number).
- `files/configs/example.json`: `{"seed": 0, "test_share": 0.2, "model": "logistic", "params": {"C": 1.0}}`.
- `files/tests/`: the same seed gives the same data and another seed does not; the shapes; the baseline; the output of the program.
- `files/docs/MODEL.md`: to fill in: what it decides and for whom, the data and its limits, the measure and why, the result against the baseline, where it fails, what it must not be used for.
- `files/README.md` and `agents.md`: one step is one file with pure functions; each random choice takes a seed; nothing is learned from test rows, scaling included (use a `Pipeline`); a result without its baseline, configuration and seed is not a result; tests take seconds, long
  training goes to `cfo farm`; PyTorch only with the captain's yes. It has a `Tests: ` item with `sh check.sh` and one file.

**First tasks** in `tasks/`, with every section of the `data` ones, all signatures, values and test names written out:
- `base-split` (small, code): `app/split.py`: `split(dataset, test_share, seed)` returns two datasets; a group is never in both; both classes are in both, else `ValueError`; the share is right within one group; the same whatever the order of the rows.
- `base-metrics` (medium, code): `app/metrics.py`: accuracy, precision, recall, F1 by hand for small tables, and `compare(y, a, b, groups, seed)`: the difference in accuracy with a 95 % interval by bootstrap over groups (1000 draws); zero divisions give 0.
- `base-train` (medium, code, `Depends on: base-split base-metrics`): `app/train.py` and `python -m app train configs/example.json`: checks the configuration (an unknown key is an error), trains `logistic` or `forest` in a `Pipeline`, writes `out/<name>/metrics.json` with the
  configuration, versions, baseline and comparison, and `model.joblib`; two runs give the same `metrics.json`, byte for byte.

**Tests.** The gate runs `tests/test_templates.sh`, which makes a project from every template and runs its tests. While you work:
`CFO_TEST_NETWORK=1 sh tests/test_templates.sh ai`. It must end with 0 failed and must not say "not run: the tests of ai".

**Out of scope.** Every file outside `templates/projects/ai/`. More dependencies, linters, Docker, CI files.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
