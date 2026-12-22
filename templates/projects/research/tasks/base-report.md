# Task `base-report`: one command makes the table and the figure

Size: medium
Kind: code
Depends on: base-sweep base-analysis

**Context budget:** read `app/__main__.py`, `app/sweep.py`, `app/analysis.py` and `tests/test_sweep.py`, once each.

**Rule.** `python -m app report STUDY` reads the runs in `out/<study>/` and writes `summary.csv` and `figure.svg` there. The same runs give the same bytes, on the same machine.

**Code.**
- `app/report.py`: `write_report(name, study, out)` returns the indexes of the runs that are missing. For each point of the grid and each name of the result, a row: the parameters of the grid, `measure`, `count`, `mean`, `sd`, `low`, `high` (6 significant digits). A point with fewer than 2 runs has only its `count`.
- The figure, with Matplotlib's `Figure` and `FigureCanvasSVG` (never `pyplot`): one panel for each measure; the first name of the grid on the horizontal axis, a line for each combination of the others, the mean with its interval as bars; axes with their names, a legend when there is more than one line.
  `svg.hashsalt` fixed with `matplotlib.rc_context`, and `metadata={"Date": None}`. A study without a grid has no figure.
- In `app/__main__.py`: `report STUDY [--out out]`. It prints `2 points, 60 runs`, or on stderr `3 runs are missing: 4, 7, 12` (at most ten, then `…`) and exit code 1, with the files written all the same. No runs at all: one line, exit code 1 and no files.

**Tests.** `tests/test_report.py`, with small studies: `test_the_table_by_hand`, `test_two_reports_are_the_same_bytes`, `test_missing_runs_are_said`, `test_no_runs`, `test_a_study_without_a_grid`, `test_the_figure_names_its_axes` (the texts are in the SVG with `svg.fonttype` `none`).

**Out of scope.** Other figures, text for a paper.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
