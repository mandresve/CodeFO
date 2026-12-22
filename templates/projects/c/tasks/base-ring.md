# Task `base-ring`: a queue of bytes between an interrupt and the program

Size: small
Kind: code

**Context budget:** read `src/core/version.h`, `src/core/version.c`, `tests/test_version.c` and `tests/check.h`, once each. Nothing else exists yet.

**Rule.** A ring of bytes over an array that the caller gives. Full and empty are an answer, never an accident: nothing is overwritten. It is safe with exactly one writer (an interrupt) and one reader.

**Code.**
- `src/core/status.h`: `enum app_status { APP_OK, APP_FULL, APP_EMPTY, APP_INVALID, APP_RANGE };`.
- `src/core/ring.h` and `ring.c`: `struct app_ring { uint8_t *data; size_t size; _Atomic size_t head; _Atomic size_t tail; };`
  - `enum app_status app_ring_init(struct app_ring *ring, uint8_t *data, size_t size)`: `APP_INVALID` for a null pointer or a size under 2. It holds `size - 1` bytes.
  - `enum app_status app_ring_push(struct app_ring *ring, uint8_t byte)`: `APP_FULL` changes nothing.
  - `enum app_status app_ring_pop(struct app_ring *ring, uint8_t *byte)`: `APP_EMPTY` leaves `*byte` as it was.
  - `size_t app_ring_count(const struct app_ring *ring)`.
- Only `push` writes `head`, only `pop` writes `tail`. Each one reads its own index with `memory_order_relaxed`, the other's with `memory_order_acquire`, and stores its own with `memory_order_release` after touching the data.
  An index goes from `size - 1` to 0 with a comparison, not with `%`.

**Tests.** `tests/test_ring.c`: `test_init_refuses_bad_arguments`, `test_order_is_kept`, `test_full_changes_nothing` (size 4 holds 3), `test_empty_leaves_the_byte`, `test_goes_around_many_times` (1000 bytes through a size of 5).

**Out of scope.** Blocks of bytes, several writers, using it in `src/main.c`.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
