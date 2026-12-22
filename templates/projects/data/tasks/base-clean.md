# Task `base-clean`: the raw rows become a clean table

Size: medium
Kind: code

**Context budget:** read `app/load.py` and `tests/test_load.py`, once each. Nothing else exists yet.

**Rule.** The table has the columns `date` (`YYYY-MM-DD`), `group` (text) and `value` (decimal number with a point), one row for
each @ITEM@. `clean(raw)` returns `(good, rejected)`: the rows of `good` have their texts trimmed and their types converted. A row
with a bad date, an empty group, or a value that is empty, not a number or not finite goes to `rejected` with its original texts and
a column `reason` (`date`, `group` or `value`, the first that fails). Exact duplicates are kept.

**Code.** A new file, `app/clean.py`, with one function: `clean(raw)`. It never changes `raw`.

**Tests.** `tests/test_clean.py`, small tables written in the test, never real data: `test_trims_and_converts`,
`test_a_bad_date_is_rejected`, `test_an_empty_group_is_rejected`, `test_a_value_that_is_not_a_number_is_rejected`,
`test_an_infinite_value_is_rejected`, `test_the_reason_is_the_first_failure`, `test_exact_duplicates_are_kept`,
`test_the_input_is_never_changed`.

**Out of scope.** Reading files, the summary and the report (tasks `base-summary` and `base-report`), other columns.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
