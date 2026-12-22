# Task `base-split`: a part to learn and a part to test, that share nobody

Size: small
Kind: code

**Context budget:** read `app/data.py` and `tests/test_data.py`, once each.

**Rule.** A group is whole in one part. The same rows in another order give the same groups in each part.

**Code.** A new file, `app/split.py`: `split(dataset, test_share, seed)` returns `(train, test)`, two `Dataset`:
- It sorts the different groups, shuffles them with `numpy.random.default_rng(seed)` and moves them to the test part until it has at least `test_share` of the rows.
- The rows of each part keep the order they had.
- `ValueError` that says what is wrong: `test_share` not between 0 and 1 (both out), fewer than 2 groups, a part that is empty or has not every class of the data.

**Tests.** `tests/test_split.py`: `test_no_group_is_in_both`, `test_every_row_is_in_one`, `test_the_share_is_right_within_one_group` (groups of different sizes), `test_the_same_seed_the_same_parts`, `test_the_order_of_the_rows_does_not_matter`, `test_bad_shares`, `test_one_group`,
`test_a_class_that_is_missing_in_a_part`.

**Out of scope.** Cross-validation, training.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
