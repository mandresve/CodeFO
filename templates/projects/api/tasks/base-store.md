# Task `base-store`: each @ITEM@ is kept in a table and survives between runs

Size: medium
Kind: code

**Context budget:** read `app/main.py` and `tests/test_health.py`, once each. Nothing else exists yet.

**Rule.** A store keeps every @ITEM@ in one SQLite file, in a table `item`: `id INTEGER PRIMARY KEY AUTOINCREMENT`,
`name TEXT NOT NULL`, `created_at TEXT NOT NULL` in UTC, ISO 8601 with seconds. A name is trimmed, 1 to 200
characters, else `ValueError`. Two may have the same name.

**Data.** The file is the path given to the store. A file that does not exist is an empty store, created with its table on the
first write; `sqlite3.connect` creates a missing file, so reading looks for it first. One connection for each call, closed at the end.

**Code.** A new file, `app/store.py`: `class Store(path)` with `all(self)` (a list of dicts, by id), `get(self, item_id)`
(the dict, or `None`), `add(self, name)` (returns the new dict), `rename(self, item_id, name)` (returns the new dict,
or `None`) and `remove(self, item_id)` (returns `True` or `False`).

**Tests.** `tests/test_store.py`, a `tmp_path` for each: `test_missing_file_is_empty_and_is_not_created`,
`test_add_then_read_with_a_new_store`, `test_names_are_trimmed_and_keep_accents`, `test_created_at_is_utc_with_seconds`,
`test_ids_are_not_used_again` (add two, remove the second, add one: its id is 3), `test_bad_names_raise_and_change_nothing`
(`""`, `"  "`, 201 letters), `test_get_unknown_id_is_none`, `test_rename_unknown_id_is_none`, `test_remove_unknown_id_is_false`.

**Out of scope.** Routes (task `base-routes`), errors (task `base-errors`), other fields, locks between two programs.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
