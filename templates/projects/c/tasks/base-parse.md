# Task `base-parse`: a text becomes a number, or says why not

Size: medium
Kind: code
Depends on: base-ring

**Context budget:** read `src/core/status.h`, `src/core/version.c`, `tests/test_version.c` and `tests/check.h`, once each.

**Rule.** An optional sign (`+` or `-`) and one or more digits, and nothing else: no spaces, no other characters. The text has a length and need not end in zero.

**Code.** A new file pair, `src/core/parse.h` and `src/core/parse.c`: `enum app_status app_parse_i32(const char *text, size_t length, int32_t *out)`.
- `APP_EMPTY`: length 0. `APP_INVALID`: a null pointer, a lone sign, or any other character. `APP_RANGE`: it does not fit in 32 bits, also with a thousand digits. A bad character wins over the range, wherever it is.
- `*out` only changes with `APP_OK`.
- It adds the digits on the negative side, which reaches one further, and checks before each multiplication. No `strtol`, `errno` nor 64 bits.

**Tests.** `tests/test_parse.c`: `test_plain_numbers` (`0`, `7`, `-7`, `+7`, `007`), `test_both_ends_of_the_range` (`2147483647`, `-2147483648`), `test_one_further_is_a_range_error` (`2147483648`, `-2147483649`, a hundred nines),
`test_bad_texts` (`-`, `+`, ` 1`, `1 `, `1a`, `--1`, `99999999999x`), `test_empty`, `test_length_wins` (`"123456"` with length 3 is 123), `test_out_is_untouched_on_error`.

**Out of scope.** Decimals, hexadecimal, other widths.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
