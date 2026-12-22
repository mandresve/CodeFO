# Task `base-settings`: the program knows where to keep its data

Size: small
Kind: code
Effort: low

**Context budget:** read `src/lib.rs`, once. Nothing else is needed.

**Rule.** The data folder is, in this order: `APP_DATA_DIR`; `XDG_DATA_HOME` and `@SLUG@` inside; `HOME` and `.local/share/@SLUG@` inside. A variable that is empty counts as not set.
With none of them there is no folder. Nothing is created.

**Code.** A new module, `src/settings.rs` (`pub mod settings;` in `src/lib.rs`), with
`pub fn data_dir(get: impl Fn(&str) -> Option<std::ffi::OsString>) -> Option<std::path::PathBuf>`. The program will pass `|name| std::env::var_os(name)`; the tests pass a closure, and never change the environment.

**Tests.** In the module: `app_data_dir_wins`, `xdg_data_home_is_next`, `default_is_in_the_home`, `empty_values_count_as_not_set`, `without_any_there_is_none`.

**Out of scope.** Settings files, other settings, using it in `src/main.rs` (task `base-commands`).

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
