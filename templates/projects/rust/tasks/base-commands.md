# Task `base-commands`: add, list and remove from the command line

Size: medium
Kind: code
Depends on: base-store base-settings

**Context budget:** read `src/main.rs`, `src/store.rs` up to its tests, `src/settings.rs` up to its tests, and `tests/cli.rs`, once each.
Pattern to copy: `info` in `src/main.rs`.

**Rule.** Three commands on the store in the file `store.txt` of the data folder:

| Command | Prints |
|---|---|
| `add NAME` | `added 3: buy bread` |
| `list` | `3  buy bread` for each, by id, two spaces between; for an empty store `nothing yet` |
| `remove ID` | `removed 3: buy bread` |

An `ID` that is not a whole number is a wrong argument (exit code 2). A `StoreError`, or having no data folder (`set APP_DATA_DIR to a folder`), is printed to stderr as `@SLUG@: ` and the message, in one line, with exit code 1.

**Code.** In `src/main.rs`: the three arms in `run`, a variant `Failure::User(String)`, and `USAGE` as `usage: @SLUG@ info | add NAME | list | remove ID`. In `README.md`, the three commands in the block of examples.

**Tests.** In `tests/cli.rs`, with a helper that sets `APP_DATA_DIR` to a new temporary folder for each test: `add_list_remove`, `list_of_nothing`, `remove_unknown_id_exits_with_1`,
`empty_name_exits_with_1`, `id_must_be_a_number`.

**Out of scope.** Changes to `src/store.rs` and `src/settings.rs`, colours, crates for arguments.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
