# Task `base-protocol`: read orders and write answers, byte by byte

Size: medium
Kind: code

**Context budget:** read `docs/PROTOCOL.md`, `firmware/src/core/checksum.h` and `test/test_checksum/test_checksum.cpp`, once each. Nothing else exists yet.

**Rule.** Every rule of `docs/PROTOCOL.md`. A bad line never changes anything.

**Code.** `firmware/src/core/protocol.h` and `protocol.cpp`, in `namespace core`:
- `class LineReader`: `bool feed(char c)` is true when `c` ends a whole valid line; `const char* body() const` is then its body, until the next `feed`; `uint16_t dropped() const` counts the lines that were too long, had no `*HH`, or a wrong sum. It stops at 65535.
  An empty line is not counted. `\r` is ignored. After 64 characters the rest is dropped up to the `\n`, and it counts once.
- `struct Order { char letter; int32_t value; };` and `bool parse_order(const char* body, Order& order)`: `S,<value>` or `P` (value 0). A value has an optional `-`, digits and nothing else, and fits in 32 bits. False leaves `order` as it was.
- `size_t write_reading(char* out, size_t size, uint32_t ms, int32_t value)`, `write_done(char* out, size_t size, char letter)`, `write_refused(char* out, size_t size, const char* reason)`: the whole line with its sum and `\n`, and a zero. They return the length, or 0 and an empty text when it does not fit.

**Tests.** `test/test_protocol/test_protocol.cpp`: `test_a_line_in_pieces`, `test_cr_is_ignored`, `test_a_bad_sum_is_dropped_and_counted`, `test_small_letters_in_the_sum_are_dropped`, `test_64_characters_fit_and_65_do_not`, `test_after_a_long_line_the_next_one_is_read`,
`test_orders`, `test_bad_orders` (`S`, `S,`, `S,1x`, `S, 1`, `S,2147483648`, `Q`), `test_both_ends_of_32_bits`, `test_the_examples_are_written` (the lines of the protocol), `test_a_small_buffer_gives_0`.

**Out of scope.** `firmware/firmware.ino` (task `base-loop`).

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
