# Task `base-store`: each @ITEM@ is kept in a file and survives between runs

Size: medium
Kind: code

**Context budget:** read `app/cli.py` lines 1–12 and `tests/test_cli.py`, once each. Nothing else exists yet.

**Rule.** A store keeps every @ITEM@ in one JSON file. Each has an `id` (whole number, 1 for the first, never used again, not even
after a removal) and a `name` (text, spaces at both ends removed, 1 to 200 characters). Two may have the same name.

**Data.** The file is `{"next_id": 3, "items": [{"id": 1, "name": "first"}, {"id": 2, "name": "second"}]}`, UTF-8, indented by 2,
`ensure_ascii=False`. A file that does not exist is an empty store; reading never creates it.

**Code.** A new file, `app/store.py`:
- `class StoreError(Exception)`: its message says what is wrong and in which file.
- `class Store`, with `__init__(self, path)` (a `pathlib.Path`; it only keeps the path), `all(self)` (list of dicts, by id),
  `add(self, name)` (returns the new dict) and `remove(self, item_id)` (returns the removed dict).
- Each method reads the file when it is called. A write goes to a temporary file in the same folder and then `os.replace`, so a crash
  never leaves half a file. `add` creates the folder when it is missing.
- `StoreError` for: an empty name, a name over 200 characters, an id that does not exist, a file that is not JSON or has another shape.
  After an error the file is exactly as it was.

**Tests.** `tests/test_store.py`, a `tempfile.TemporaryDirectory()` in each: `test_missing_file_is_empty_and_is_not_created`,
`test_add_then_read_with_a_new_store`, `test_names_are_trimmed_and_keep_accents`, `test_ids_are_not_used_again` (add two, remove the
second, add one: its id is 3), `test_bad_names_change_nothing` (`""`, `"  "`, 201 letters; compare the bytes of the file),
`test_remove_unknown_id`, `test_broken_file_is_an_error_and_stays` (`{oops` and `[]`).

**Out of scope.** Commands (task `base-commands`), other fields, locks between two programs.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
