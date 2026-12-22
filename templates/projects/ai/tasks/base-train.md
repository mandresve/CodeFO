# Task `base-train`: one command, one configuration, one result that can be repeated

Size: medium
Kind: code
Depends on: base-split base-metrics

**Context budget:** read `app/__main__.py`, `app/data.py`, `app/split.py`, `app/metrics.py`, `app/baseline.py`, `configs/example.json` and `tests/test_main.py`, once each.

**Rule.** `python -m app train configs/example.json` trains with the example data and writes `out/example/metrics.json` and `out/example/model.joblib`. Two runs give the same `metrics.json`, byte for byte.

**Code.**
- `app/train.py`: `class ConfigError(Exception)`; `read_config(path)`: exactly the keys `seed` (whole, 0 or more), `test_share` (0 to 1, both out), `model` (`logistic` or `forest`) and `params` (an object). Not JSON, a key too many or missing, or a bad value is a `ConfigError` that names it.
- `make_model(config)`: a `Pipeline` of `StandardScaler` and `LogisticRegression` or `RandomForestClassifier`, with `params` and `random_state` the seed; a parameter that the model does not have is a `ConfigError`.
- `train(config, dataset)` returns `(model, result)`; it splits, fits the model and `MostFrequent` on the training part, and measures both on the test part. `result` has `config`, `rows` (`train`, `test`), `model` and `baseline` (their `scores`), `comparison`, and `versions` (Python, NumPy, scikit-learn).
- `app/__main__.py`: the commands `info` (what it prints now, the default) and `train CONFIG [--out out]`. It writes with `sort_keys=True`, `indent=2` and floats rounded to 6 decimals, first to a temporary file and then `os.replace`. It prints `accuracy 0.88, baseline 0.52, difference 0.37 (0.25 to 0.47)`. `ConfigError`: one line and exit code 1.

**Tests.** `tests/test_train.py`: `test_each_bad_configuration_names_the_problem`, `test_it_beats_the_baseline_on_the_example` (the interval leaves 0 out), `test_the_scaler_only_saw_the_training_rows` (its `mean_`), `test_forest_works_too`, `test_two_runs_write_the_same_bytes`, `test_a_bad_configuration_exits_with_1_and_writes_nothing`.

**Out of scope.** Your own data (the captain writes that task with the user), searching parameters, other models.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
