# Task `base-summary`: one row per group

Size: small
Kind: code
Depends on: base-clean

**Context budget:** read `app/clean.py`, once. Nothing else is needed.

**Rule.** `summarise(good)` returns, by group, sorted by name: `group`, `count`, `total`, `mean`, `median`, `first_date`,
`last_date`. An empty table gives an empty one with those columns.

**Code.** A new file, `app/summary.py`, with one function: `summarise(good)`. It never changes `good`.

**Tests.** `tests/test_summary.py`, small tables written in the test, never real data: `test_one_row_per_group_sorted_by_name`,
`test_count_total_and_mean`, `test_median_of_an_even_group`, `test_first_and_last_date`, `test_an_empty_table_keeps_the_columns`.

**Out of scope.** Reading files, the report (task `base-report`), other columns.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
