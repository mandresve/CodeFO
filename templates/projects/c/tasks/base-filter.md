# Task `base-filter`: two filters for readings, without `float`

Size: medium
Kind: code
Depends on: base-ring

**Context budget:** read `src/core/status.h`, `src/core/ring.h`, `tests/test_ring.c` and `tests/check.h`, once each.

**Rule.** A moving average of the last N readings and a median of a few, exact and with memory by the caller.

**Code.** A new file pair, `src/core/filter.h` and `src/core/filter.c`:
- `struct app_mean { int32_t *data; size_t size; size_t count; size_t next; int64_t sum; };`
- `enum app_status app_mean_init(struct app_mean *mean, int32_t *data, size_t size)`: `APP_INVALID` for a null pointer, a size of 0 or over 65536.
- `int32_t app_mean_add(struct app_mean *mean, int32_t value)`: the mean of the values so far, at most the last `size`, rounded to the nearest, halves away from zero. The sum takes the oldest out and puts the new one in; it is never added up again.
- `enum app_status app_median(const int32_t *values, size_t count, int32_t *out)`: `count` is 3 or 5, else `APP_INVALID`; it does not change `values`.

**Tests.** `tests/test_filter.c`: `test_mean_before_it_is_full` (size 4: 10, 20 give 10, 15), `test_mean_forgets_the_oldest` (size 2: 1, 3, 5 give 1, 2, 4), `test_mean_rounds_away_from_zero` (size 2: 1, 2 give 1, 2; -1, -2 give -1, -2),
`test_mean_at_the_ends_of_the_range` (size 3 full of `INT32_MIN`, then of `INT32_MAX`), `test_median_of_3_and_5` (every order of 1, 2, 3; and 5, 1, 4, 2, 3), `test_median_refuses_other_counts`, `test_init_refuses_bad_arguments`.

**Out of scope.** Other filters, `float`, using it in `src/main.c`.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
