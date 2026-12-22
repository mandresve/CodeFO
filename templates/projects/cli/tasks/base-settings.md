# Task `base-settings`: the program knows where to keep its data

Size: small
Kind: code
Effort: low

**Context budget:** read `app/cli.py` lines 1–12, once. Nothing else is needed.

**Rule.** The data folder is, in this order: the environment variable `APP_DATA_DIR` when it is set and not empty; else
`$XDG_DATA_HOME/@SLUG@` when `XDG_DATA_HOME` is set and not empty; else `~/.local/share/@SLUG@`. A `~` at the start is expanded. Nothing
is created.

**Code.** A new file, `app/settings.py`, with one function: `data_dir(env=None)`. `env` is a mapping, `os.environ` when it is `None`. It
returns a `pathlib.Path`.

**Tests.** `tests/test_settings.py`, passing a dict as `env`: `test_app_data_dir_wins`, `test_xdg_data_home_is_next`,
`test_default_is_in_the_home`, `test_empty_values_count_as_not_set`, `test_tilde_is_expanded`, `test_nothing_is_created`.

**Out of scope.** Settings files, other settings, using the function in `app/cli.py` (task `base-commands`).

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
