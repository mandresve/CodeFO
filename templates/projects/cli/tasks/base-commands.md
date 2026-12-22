# Task `base-commands`: add, list and remove from the command line

Size: medium
Kind: code
Depends on: base-store base-settings

**Context budget:** read `app/cli.py`, `app/store.py`, `app/settings.py` and `tests/test_cli.py`, once each.
Pattern to copy: `cmd_info` and its parser in `app/cli.py`.

**Rule.** Three commands on the store at `data_dir() / "store.json"`:

| Command | Prints | Help |
|---|---|---|
| `add NAME` | `added 3: buy bread` | `add a new @ITEM@` |
| `list` | `3  buy bread` for each, by id, two spaces between; for an empty store `nothing yet` | `show every @ITEM@` |
| `remove ID` | `removed 3: buy bread` | `remove one by its id` |

`ID` is a whole number (argparse `type=int`). Each ends with 0. A `StoreError` becomes a `UserError` with the same message, so it is one
line and exit code 1.

**Code.** In `app/cli.py`: `cmd_add`, `cmd_list`, `cmd_remove`, their parsers in `build_parser()` in that order after `info`, and one
helper `open_store()` that returns the `Store`. In `README.md`, add the three commands to the block of examples.

**Tests.** In `tests/test_cli.py`, a new class that sets `APP_DATA_DIR` to a temporary folder with `mock.patch.dict(os.environ, ...)`:
`test_add_list_remove`, `test_list_of_nothing`, `test_remove_unknown_id_exits_with_1`, `test_empty_name_exits_with_1`,
`test_id_must_be_a_number` (exit code 2).

**Out of scope.** Changes to `app/store.py` and `app/settings.py`, colours, other output formats.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
