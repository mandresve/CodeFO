# Task `base-store`: each @ITEM@ is kept in a file and survives between runs

Size: medium
Kind: code

**Context budget:** read `src/lib.rs`, once. Nothing else is needed.

**Rule.** A store keeps every @ITEM@ in one text file. Each has an `id` (whole number, 1 for the first, never used again, not even after a removal) and
a `name` (spaces at both ends removed, 1 to 200 characters, without line breaks or other control characters). Two may have the same name.

**Data.** UTF-8. The first line is `next 3`; then one line for each, by id: the id, a tab, the name. A file that does not exist is an empty store; reading
never creates it.

**Code.** A new module, `src/store.rs` (`pub mod store;` in `src/lib.rs`):
- `pub struct Item { pub id: u64, pub name: String }` with `Debug, Clone, PartialEq, Eq`.
- `pub enum StoreError { BadName, NotFound(u64), Broken { path: PathBuf, line: usize }, Io { path: PathBuf, source: std::io::Error } }`, with `Display` and `Error`
  (`source()` for `Io`). Messages: `the name must have 1 to 200 characters, in one line`; `there is no 7`; `PATH, line 2: not a valid entry`; `PATH: ` and the system's error.
- `pub struct Store`, with `Store::new(path: impl Into<PathBuf>)`, `all(&self) -> Result<Vec<Item>, StoreError>`, `add(&self, name: &str) -> Result<Item, StoreError>` and
  `remove(&self, id: u64) -> Result<Item, StoreError>`.
- Each method reads the file. A write goes to a file next to it with `.new` at the end of its name, then `std::fs::rename`. `add` creates the folder when it is missing.
- `Broken` for: a first line that is not `next N`, an id that is not a number, is 0, is repeated or is not under `next`, a line without a tab, a bad name. After an error the file is exactly as it was.

**Tests.** In the module, each with its own folder under `std::env::temp_dir()` (process id and test name; removed at the end): `missing_file_is_empty_and_is_not_created`,
`add_then_read_with_a_new_store`, `names_are_trimmed_and_keep_accents`, `ids_are_not_used_again`, `bad_names_change_nothing` (empty, spaces, 201 letters, `a\nb`, `a\tb`; compare the bytes), `remove_unknown_id`,
`each_broken_file_says_its_line_and_stays`.

**Out of scope.** Commands (task `base-commands`), other fields, locks between two programs, crates.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
