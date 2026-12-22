# Task `base-link`: a real board, through its serial port

Size: medium
Kind: code
Depends on: base-protocol

**Context budget:** read `docs/PROTOCOL.md`, `app/simulated.py`, `app/protocol.py` and `tests/test_simulated.py`, once each.

**Rule.** The link has the three methods of `SimulatedBoard`, never makes its caller wait, and comes back by itself when the cable is put in again.

**Code.** A new file, `app/link.py`, the only one that imports `serial`:
- `class SerialLink(port, open_port=serial.Serial, retry_s=1.0, alive_s=1.0)`. One daemon thread opens `open_port(port, 115200, timeout=0.1, write_timeout=1)`, reads with `read(256)`, joins the pieces into lines and keeps them in a `deque(maxlen=1000)`; a piece of over 64 characters
  without an end is dropped up to the next `\n`. It also writes what is waiting, and `order_alive()` each `alive_s`.
- `serial.SerialException` and `OSError` close the port, and after `retry_s` it is opened again. What was waiting to be written is thrown away then: an old order must not reach the board later.
- `read_lines()` returns the lines that came. `write_line(line)` leaves it for the thread; when it is not connected, it is thrown away and returns `False`, else `True`. `close()` ends the thread, within 1 second, and the port; twice is fine.
- `state()`: `connecting`, `connected` or `closed`. Waits use a `threading.Event`, so `close()` cuts them.
- `ports()` returns `[(device, description)]` from `serial.tools.list_ports.comports()`, sorted.

**Tests.** `tests/test_link.py`, with a fake port and times of 0.01 s; a helper waits for a condition at most 2 s: `test_lines_in_pieces`, `test_a_line_without_an_end_is_dropped`, `test_it_says_that_it_is_there`, `test_orders_are_written_with_their_end`, `test_the_cable_comes_out_and_in` (the state, and that an
order given meanwhile is never written), `test_a_port_that_does_not_open_is_tried_again`, `test_close_twice_ends_the_thread`.

**Out of scope.** The window, other speeds.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
