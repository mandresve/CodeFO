# Task `base-protocol`: lines become readings and answers

Size: small
Kind: code

**Context budget:** read `docs/PROTOCOL.md`, `app/checksum.py` and `tests/test_checksum.py`, once each.

**Rule.** Every rule of `docs/PROTOCOL.md`: a line of over 64 characters, with a bad sum, an unknown shape or a number that does not fit is nothing.

**Code.** A new file, `app/protocol.py`:
- Frozen dataclasses `Reading(ms: int, value: int)`, `Done(letter: str)`, `Refused(reason: str)`.
- `parse(line)` returns one of them or `None`. `ms` is from 0 to 4294967295, `value` from -2147483648 to 2147483647: an optional `-` only in `value`, then ASCII digits. The letter is `S` or `P`; the reason, `range` or `format`.
- `order_target(value: int)` returns `S,<value>*HH`; a value out of 32 bits is a `ValueError`. `order_alive()` returns `P*50`. Without the end of the line.

**Tests.** `tests/test_protocol.py`: `test_the_examples`, `test_both_ends_of_32_bits`, `test_one_further_is_nothing`, `test_what_is_not_a_line_is_nothing` (`""`, `T,1`, `T,1,2,3`, `T,-1,2`, `T, 1,2`, `T,1,+2`, `T,1,٣`, `A,X`, `E,other`, all with a right sum when it can have one),
`test_64_characters_fit_and_65_do_not`, `test_orders`, `test_a_target_out_of_32_bits`.

**Out of scope.** The port (task `base-link`), the window.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
