# Task `base-panel`: see the last minute, set a target, record

Size: medium
Kind: ui
Depends on: base-live base-recorder

**Context budget:** read the three files of `public/`, `app/main.py`, `tests/test_main.py` and `docs/DESIGN.md`, and the signatures of `app/hub.py` and `app/recorder.py`, once each.

**Rule.** A person sees at once whether the board is there and how old the value is.

**Code.**
- `app/main.py`: `create_app(board=None, recordings="recordings")`; `POST /api/record` with `{"on": true}` returns `{"file": "2026-01-02_101500.csv"}` or `{"file": null}`, twice is fine; `GET /api/record` the same. A subscriber of the hub writes each reading. A folder that cannot be written is
  500 `{"error": "could not record"}`. Same check of the `Origin`. Add `recordings/` to `.gitignore`.
- `public/main.js`: the readings come by `WS /api/live`; when it closes, it connects again after 1, 2, 4 and then each 5 seconds. The last 60 seconds are drawn on a `<canvas>` with the colours of `:root`, sharp on any screen (`devicePixelRatio`), at most once a frame, with the
  lowest and highest value written at the side. The canvas has a `role="img"` and an `aria-label` with the last value, renewed every 5 seconds.
- `public/index.html`: a form with a number from 0 to 100, step 0.001, `Set target`; a button `Record`, with `aria-pressed`.
- A reading over 1 second old: the class `old` and `old: 3 s`.

**Strings / UI.** States: `connecting…`, `connected`, `no connection`, `old: 3 s`. Answers: `target set`, `refused: out of range`, `the board does not answer`. Recording: `recording to 2026-01-02_101500.csv`, `could not record`. No state is told by colour alone.

**Tests.** In `tests/test_main.py`: `test_record_writes_the_readings`, `test_record_twice_is_the_same_file`, `test_record_stops_at_the_end`, `test_record_from_another_origin`, `test_the_page_has_what_main_js_looks_for` (each `#id` of `querySelector` is in the HTML).

**Out of scope.** Downloading recordings, choosing the port, users.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
