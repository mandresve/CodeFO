# Task `base-packages`: know what was lost on the way

Size: small
Kind: code

**Context budget:** read `app/boards.py` and `tests/test_boards.py`, once each. Nothing else is needed.

**Rule.** Each sample has a package number that goes up by one and starts again after `modulo - 1`. A jump means that samples were lost. A gap of a whole turn cannot be seen: the function says at least how many.

**Code.** A new file, `app/packages.py`, without BrainFlow:
- `gaps(numbers, modulo=256, per_package=1)` returns a list of `(position, missing)`: before the sample `position`, `missing` samples were lost. With `per_package=2` each number comes twice.
- `lost(numbers, modulo=256, per_package=1)`: the sum.
- A number that is repeated more than `per_package` times in a row is not a loss. A number that is not whole, or not from 0 to `modulo - 1`, is a `ValueError` with its position. Fewer than two numbers: no gaps.

**Tests.** `tests/test_packages.py`: `test_nothing_lost` (0 to 255 and again from 0), `test_one_lost`, `test_lost_at_the_turn` (254, 1: two are missing), `test_several_gaps`, `test_each_number_twice` (1, 1, 2, 2, 4, 4: two samples), `test_repeated_is_not_lost`, `test_short`, `test_bad_numbers`.

**Out of scope.** Putting NaN in the signal (task `base-record`).

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
