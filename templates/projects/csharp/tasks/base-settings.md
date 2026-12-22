# Task `base-settings`: the program knows where to keep its data

Size: small
Kind: code
Effort: low

**Context budget:** read `src/Core/Info.cs`, once. Nothing else is needed.

**Rule.** The data folder is `APP_DATA_DIR` when that variable is set and not empty; else the folder `@SLUG@` inside the one of the system for a program's data
(`Environment.SpecialFolder.LocalApplicationData`). Nothing is created. When the system gives no folder, it is an `InvalidOperationException` with `set APP_DATA_DIR to a folder`.

**Code.** A new file, `src/Core/Settings.cs`: `public static class Settings` with `public static string DataFolder(Func<string, string?>? variable = null, string? systemFolder = null)`; without arguments it uses
`Environment`. The tests give both, and never change the environment.

**Tests.** `tests/SettingsTests.cs`: `The_variable_wins`, `An_empty_variable_counts_as_not_set`, `Otherwise_it_is_in_the_folder_of_the_system`, `Without_a_folder_it_says_what_to_do`.

**Out of scope.** Settings files, other settings, using it in `src/App` (task `base-screen`).

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
