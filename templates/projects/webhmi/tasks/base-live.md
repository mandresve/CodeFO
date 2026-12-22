# Task `base-live`: every page gets each reading at once, and can set the target

Size: medium
Kind: code
Depends on: base-link

**Context budget:** read `app/main.py`, `app/simulated.py`, `app/protocol.py`, `tests/test_main.py` and `docs/PROTOCOL.md`, once each.

**Rule.** One task owns the board. Clients never touch it, and a slow one never holds up the others.

**Code.**
- `app/hub.py`: `class Hub(board, poll_s=0.05)`:
  - `async run()` reads the board each `poll_s` until it is cancelled; `latest` is the last reading as a dict, or both `None`.
  - `subscribe()` returns an `asyncio.Queue(maxsize=100)`, `unsubscribe(queue)`. A full queue loses its oldest reading.
  - `async set_target(value, timeout_s=1.0)`: one at a time (`asyncio.Lock`); returns `"done"`, `"range"`, `"format"` or `"silent"`. Answers that nobody waits for are ignored.
- `app/main.py`: `create_app(board=None)` with a `lifespan` that starts the hub and at the end cancels it and closes the board. `GET /api/latest` reads from the hub.
  - `WS /api/live`: sends `{"ms": 1500, "value": 23750}` for each reading, the last one first.
  - `POST /api/target` with `{"value": 25000}` (a whole number of 32 bits, else 422): 200 `{"status": "done"}`, 409 `{"error": "range"}`, 504 `{"error": "silent"}`.
  - Both are refused with 403 when there is an `Origin` whose host and port are not those of `Host`: another web page must not move the hardware.

**Tests.** `tests/test_hub.py` (`asyncio.run`, a fake board): `test_every_client_gets_each_reading`, `test_a_slow_client_loses_the_oldest`, `test_target_answers`, `test_silence`. In `tests/test_main.py` (`with TestClient(...)`): `test_live_sends_readings`, `test_target`,
`test_target_out_of_range_is_409`, `test_a_bad_value_is_422`, `test_another_origin_is_refused` (both routes), `test_the_board_is_closed_at_the_end`.

**Out of scope.** The page (task `base-panel`), users, recording.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
