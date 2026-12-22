# Task `base-analysis`: a number and how sure it is

Size: medium
Kind: code

**Context budget:** read `app/model.py` and `tests/test_model.py`, once each. Nothing else is needed.

**Rule.** No result goes without its interval.

**Code.** A new file, `app/analysis.py`, with NumPy only:
- `summarise(values, seed, draws=2000)` returns a dict: `count`, `mean`, `sd` (n - 1), `low` and `high`: the 95 % interval of the mean by bootstrap (`default_rng(seed)`, percentiles 2.5 and 97.5).
- `compare(a, b, seed, draws=2000)` returns `difference` (mean of `a` less mean of `b`), `low`, `high` (each group is drawn on its own) and `cohen_d` (with the pooled standard deviation; `None` when that is 0).
- Fewer than 2 values in a group, or one that is not finite, is a `ValueError` that says which group and how many.

**Tests.** `tests/test_analysis.py`: `test_a_summary_by_hand` (2, 4, 4, 4, 5, 5, 7, 9: mean 5, sd 2.13809), `test_equal_values_have_no_width`, `test_a_difference_by_hand` (1, 2, 3 and 3, 4, 5: -2, d -2), `test_no_spread_has_no_d`, `test_the_same_seed_the_same_interval`,
`test_the_interval_is_right_most_of_the_time` (200 samples of 30 normal numbers, fixed seeds: the interval has the true mean in 180 to 199 of them), `test_too_few_and_not_finite`.

**Out of scope.** p-values, other tests, reading files.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
