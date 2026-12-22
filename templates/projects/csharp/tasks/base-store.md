# Task `base-store`: each @ITEM@ is kept in a file and survives between runs

Size: medium
Kind: code

**Context budget:** read `src/Core/Info.cs` and `tests/WindowTests.cs`, once each. Nothing else is needed.

**Rule.** A store keeps every @ITEM@ in one JSON file. Each has an `Id` (whole number, 1 for the first, never used again, not even after a removal), a `Name` (spaces at
both ends removed, 1 to 200 characters) and `Done` (`false` at first). Two may have the same name.

**Data.** `{"nextId": 3, "items": [{"id": 1, "name": "first", "done": false}]}`, UTF-8, indented, with `System.Text.Json` and names in camelCase. A file that does not exist is an empty
store; reading never creates it.

**Code.** A new file, `src/Core/Store.cs`:
- `public sealed record Item(int Id, string Name, bool Done);`
- `public sealed class StoreException(string message, Exception? inner = null) : Exception(message, inner);`: its message says what is wrong and in which file.
- `public sealed class Store(string path)` with `Task<IReadOnlyList<Item>> AllAsync(CancellationToken)`, `Task<Item> AddAsync(string name, CancellationToken)`,
  `Task<Item> SetDoneAsync(int id, bool done, CancellationToken)` and `Task RemoveAsync(int id, CancellationToken)`. The token is optional (`= default`).
- One change at a time (`SemaphoreSlim`). A write goes to a file next to it with `.new` at the end, then `File.Move(..., overwrite: true)`. `AddAsync` creates the folder when it is missing.
- `StoreException` for: a bad name, an id that does not exist, a file that is not JSON or has another shape (ids over 0, different, under `nextId`; good names). After an error the file is exactly as it was.

**Tests.** `tests/StoreTests.cs`, with `[Fact]` and a temporary folder for each, removed at the end: `A_missing_file_is_empty_and_is_not_created`, `What_is_added_is_there_for_a_new_store`,
`Names_are_trimmed_and_keep_accents`, `Ids_are_not_used_again`, `Bad_names_change_nothing` (`[Theory]`: `""`, `"  "`, 201 letters), `Done_is_kept`, `An_unknown_id_is_an_error`,
`A_broken_file_is_an_error_and_stays` (`{oops`, `[]`, a repeated id), `Twenty_adds_at_once_are_all_kept`.

**Out of scope.** Screens (task `base-screen`), other fields, two programs with the same file.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
