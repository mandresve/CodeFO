# Task `base-metrics`: how good, and how sure

Size: medium
Kind: code

**Context budget:** read `app/data.py`, `app/baseline.py` and `tests/test_baseline.py`, once each.

**Rule.** Measures for two classes, 0 and 1 (1 is the one that is looked for), and whether a model is really better than another.

**Code.** A new file, `app/metrics.py`, with NumPy only:
- `scores(y, answers)` returns a dict of `float`: `accuracy`, `precision`, `recall`, `f1`. A division by zero is `0.0`.
- `compare(y, a, b, groups, seed, draws=1000)` returns `{"difference": ..., "low": ..., "high": ...}`: accuracy of `a` less that of `b`, and its 95 % interval by bootstrap: each draw takes as many groups as there are, with replacement, with all their rows; percentiles 2.5 and 97.5.
- `ValueError` for different lengths, no rows, or an answer that is not 0 nor 1.

**Tests.** `tests/test_metrics.py`: `test_a_table_by_hand` (3 true positives, 1 false positive, 2 false negatives, 4 true negatives: 0.7, 0.75, 0.6, 0.6667), `test_nothing_found_is_zero`, `test_equal_answers_have_no_difference` (0, 0, 0), `test_a_clear_difference_leaves_zero_out`,
`test_the_same_seed_the_same_interval`, `test_whole_groups_are_drawn` (one group of 100 rows where only `a` is right, one of 100 where only `b` is: the interval is -1 to 1), `test_bad_input`.

**Out of scope.** More than two classes, curves, figures.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
