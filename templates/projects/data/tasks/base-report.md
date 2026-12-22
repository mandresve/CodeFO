# Task `base-report`: one command makes the report again from the raw data

Size: medium
Kind: code
Depends on: base-clean base-summary

**Context budget:** read `app/load.py`, `app/clean.py`, `app/summary.py` and `app/__main__.py`, once each.

**Rule.** `write_report(raw_dir, out_dir)` reads every `*.csv` in `raw_dir` by name, cleans them, summarises them and writes to
`out_dir`: `summary.csv`, `rejected.csv` and `report.md`. `report.md` has the counts of files, good and rejected rows, and the
summary as a Markdown table written by hand, without `tabulate`. The same input gives the same bytes. No csv file is a `DataError`,
one line and exit code 1.

**Code.** A new file, `app/report.py`, with `write_report(raw_dir, out_dir)`. `app/__main__.py` uses it: the command that counts
the raw files becomes the command that writes the report.

**Tests.** `tests/test_report.py`, files made in `tmp_path`: `test_it_writes_the_three_files`, `test_the_counts_in_report_md`,
`test_the_summary_table_is_written_by_hand`, `test_the_same_input_gives_the_same_bytes`, `test_no_csv_file_is_an_error`,
`test_main_writes_the_report`, `test_main_without_csv_files_exits_with_1`.

**Out of scope.** Other output formats, `tabulate`, other commands.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
