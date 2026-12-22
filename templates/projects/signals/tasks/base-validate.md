# Task `base-validate`: does it work for a new person?

Size: medium
Kind: code
Depends on: base-windows base-detect

**Context budget:** read `app/recording.py`, `app/synthetic.py`, `app/events.py` and `tests/test_synthetic.py`, once each.

**Rule.** Each subject is left out once, with all their recordings. What was learned never saw that subject.

**Code.** A new file, `app/validate.py`:
- `by_subject(recordings, fit, score, seed, draws=1000)`: for each subject, in order, `model = fit(others)` and `score(model, theirs)` (a `float`). Returns a frozen dataclass `Validation`: `scores` (a dict by subject), `mean`, `sd` (n - 1), `low`, `high` (95 % interval of the mean by bootstrap over subjects,
  `default_rng(seed)`, percentiles). Fewer than 3 subjects, or a score that is not finite, is a `ValueError` that names the subject or how many there are.
- `bland_altman(a, b)`: one pair of measures for each subject: a dict with `bias` (mean of `a - b`), `low` and `high` (bias ± 1.96 standard deviations, n - 1) and `count`. Different lengths, fewer than 3 or not finite: `ValueError`.

**Tests.** `tests/test_validate.py`: `test_fit_never_gets_the_subject_that_is_left_out` (two recordings for each of four subjects; it keeps what `fit` got), `test_the_summary_by_hand`, `test_the_same_seed_the_same_interval`, `test_the_order_of_the_recordings_does_not_matter`, `test_too_few_subjects`, `test_a_score_that_is_not_finite_names_the_subject`,
`test_bland_altman_by_hand` (10, 12, 14 and 11, 12, 13: bias 0, limits ±1.96), `test_bland_altman_refuses`.

**Out of scope.** Choosing parameters inside the training subjects, figures.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
