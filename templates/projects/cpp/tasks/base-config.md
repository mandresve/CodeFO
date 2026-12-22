# Task `base-config`: the settings are a text of lines `key = value`

Size: medium
Kind: code

**Context budget:** read `src/core/version.h`, `src/core/version.cpp`, `tests/test_version.cpp` and `tests/check.h`, once each. Nothing else exists yet.

**Rule.** `parse_config(std::string_view text)` reads a text of lines:
- `key = value`, trimmed at both ends; `#` starts a comment; an empty line is skipped; CRLF is accepted.
- No `=`, an empty key or a repeated key is an error `line 3: ...` (the first line is 1) and the map is empty.
- The result is a struct with a `std::map<std::string, std::string>` and an `error` (empty when fine).

**Code.** A new file pair, `src/core/config.h` and `src/core/config.cpp`:
- `struct Config { std::map<std::string, std::string> values; std::string error; }`.
- `Config parse_config(std::string_view text)`.
- `int get_int(const Config& config, const std::string& key, int fallback)`: the value of `key` when it is a whole number
  that fits in an `int`, else `fallback`.

**Tests.** `tests/test_config.cpp`: `test_keys_and_values_are_trimmed`, `test_comments_and_empty_lines`, `test_crlf_is_accepted`,
`test_missing_equals_is_an_error`, `test_empty_key_is_an_error`, `test_repeated_key_is_an_error_and_the_map_is_empty`,
`test_error_says_the_line` (it says `line 3: ...`), `test_get_int_fallback` (a missing key, a value that is not a number, a number
that does not fit).

**Out of scope.** Reading the file from disk, other types, using it in `src/main.cpp` (task `base-state`).

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
