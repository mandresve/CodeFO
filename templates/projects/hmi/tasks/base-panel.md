# Task `base-panel`: connect, set a target, record

Size: medium
Kind: ui
Depends on: base-link base-recorder

**Context budget:** read `app/window.py`, `app/__main__.py`, `tests/test_window.py` and `docs/DESIGN.md`, and the signatures of `app/link.py`, `app/recorder.py` and `app/protocol.py`, once each.

**Rule.** A person sees at once which board it is, whether it is there, and how old the value is.

**Code.** `MainWindow(make_board, ports, recordings_folder, clock=time.monotonic)`; `make_board(None)` gives the simulated board, `make_board(device)` a link. `app/__main__.py` gives the real ones, and `recordings/` (add it to `.gitignore`).
- A row above the value: a list with `Simulated` and the ports, a button `Connect` / `Disconnect`, and the state in words. The list is read again each time it is opened, and is off while connected.
- Under the plot: a spin box from 0.000 to 100.000, the button `Set target`, and the answer; the button `Record` / `Stop recording`, with the name of the file.
- A reading over 1 second old: the value stays, in the muted colour, with `(old: 3 s)`. An answer that does not come in 1 second is `no answer`.
- A new connection empties the plot and the value. Closing the window stops the recording and closes the board.

**Strings / UI.** States: `not connected`, `connecting…`, `connected`, `simulated`. Answers: `target set`, `refused: out of range`, `refused: format`, `no answer`. An error of the file: `could not record: ` and the reason. Every control has an accessible name and works with the keyboard; no state is told by colour alone.

**Tests.** In `tests/test_window.py`, with fake boards and a clock given by hand: `test_it_starts_not_connected`, `test_connect_and_disconnect`, `test_the_target_is_sent_in_thousandths` (25.5 is `S,25500`), `test_each_answer_in_words`, `test_no_answer_after_a_second`, `test_an_old_reading_says_so`,
`test_record_writes_the_readings`, `test_closing_stops_everything`.

**Out of scope.** Remembering the port, several boards, changes to `link.py` and `recorder.py`.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
