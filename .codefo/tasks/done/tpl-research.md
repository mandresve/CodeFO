# Task `tpl-research`: a project template for scientific research with code

Size: medium
Kind: code
Depends on: tpl-data

**Context budget:** read `docs/TEMPLATES.md`, then every file under `templates/projects/data/`, once each: that is the pattern to copy, with the same style
and level of detail, tasks included. Do not read `bin/cfo` nor `tests/`.

**Data that is the same in every template.** Files say `@NAME@` (the project) and `@SLUG@` (the same in small letters with `-`). `@ABOUT@` only in
`README.md`. It has to run on macOS and on any Linux, with only what `NEEDS` lists, also on a machine without a screen or a serial port.

**Rule.** `cfo init --template research` gives a computational study that another person can repeat: the question and the analysis are written before the results, and each figure comes from one command.

`README.md` starts with `# @NAME@` and `@ABOUT@`, as in the pattern: CodeFO puts its header, badges and footer. `BADGES='...'` in `template.conf` names the main libraries that
`NEEDS` does not have, such as `FastAPI, SQLite 3`; no badge for Python, C++ or CMake versions already in `NEEDS`.

**Files**, all in `templates/projects/research/`; `check.sh` and `conftest.py` come from the shared part `pycheck`: do not copy them. Python 3.9: `Optional[str]`, never `str | None`.
- `template.conf`: `TITLE='Scientific research: simulations and experiments that can be repeated'`, `TEST='sh check.sh'`, `NEEDS='python3 3.9'`, `INCLUDE='pycheck notebooks'`, `NETWORK=1` with the comment, `IGNORE='data/raw/* !data/raw/README.md out/'`. No `QUESTIONS`.
- `files/requirements.txt`: `numpy>=1.26,<3`, `scipy>=1.11,<2`, `matplotlib>=3.8,<4`, `pytest>=8,<9`. `files/data/raw/README.md` as in `data`.
- `files/docs/STUDY.md`: to fill in, in this order: question, hypotheses (what would prove each one wrong), method, variables with their units, how many runs and why, the analysis decided before seeing results, then results, limits, and changes to the plan with their date.
- `files/app/model.py`: `simulate(params, seed)` returns a dict; the example is a random walk (`steps`, `drift`) that returns `{"final": ..., "largest": ...}`, with `numpy.random.default_rng(seed)`; a bad parameter is a `ValueError` that names it.
- `files/app/__main__.py`: `run STUDY --seed N` reads `files/studies/example.json` (`{"params": {"steps": 1000, "drift": 0.0}}`) and prints the result as one line of JSON.
- `files/tests/`: the same seed gives the same result; with `drift` 1 and no noise the known exact answer (add the parameter `noise`, 1.0 by default); bad parameters; the program.
- `files/README.md` and `agents.md`: the model is pure and each random choice takes a seed; a model is tested against a case with a known answer; units in the names (`time_s`); results are never edited by hand, nor in git; the crew never invents data, references or results; big
  sweeps go to `cfo farm --sweep`, which works on this machine too. It has a `Tests: ` item with `sh check.sh` and one file.

**First tasks** in `tasks/`, with every section of the `data` ones, all signatures, values and test names written out:
- `base-sweep` (medium, code): `app/sweep.py` and `python -m app sweep STUDY --index I`: `{"params": {...}, "grid": {"drift": [0, 0.1]}, "seeds": 30}` is a list in a fixed order; run `I` writes `out/<study>/run-<I>.json` (parameters, seed, result, versions) through a temporary
  file; one that is already there is not run again; `--all` runs every one; `--count` prints how many.
- `base-analysis` (medium, code): `app/analysis.py`: `summarise(values, seed)`: count, mean, standard deviation (n - 1), 95 % interval of the mean by bootstrap; `compare(a, b, seed)`: difference, its interval and Cohen's d; fewer than 2 values or not finite is a `ValueError`.
- `base-report` (medium, code, `Depends on: base-sweep base-analysis`): `python -m app report STUDY`: `out/<study>/summary.csv` and `figure.svg` (mean and interval for each point of the grid, axes with names, matplotlib `Agg`, fixed `svg.hashsalt` and no date: the same input gives the same
  bytes); it says which runs are missing.

**Tests.** The gate runs `tests/test_templates.sh`, which makes a project from every template and runs its tests. While you work:
`CFO_TEST_NETWORK=1 sh tests/test_templates.sh research`. It must end with 0 failed and must not say "not run: the tests of research".

**Out of scope.** Every file outside `templates/projects/research/`. More dependencies, linters, Docker, CI files.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
