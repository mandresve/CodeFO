# @NAME@

@ABOUT@

```sh
sh check.sh                                 # the tests, without a board
.venv/bin/python -m uvicorn app.main:app    # the panel: http://127.0.0.1:8000, for now with a simulated board
```

It needs Python 3.9 or newer. On Linux your user must be in the group `dialout` to open a serial port. A board with the firmware of CodeFO's `firmware` template speaks the same
protocol, `docs/PROTOCOL.md`.

**It only listens on this computer, on purpose.** Whoever reaches the panel can move the hardware. Before opening it to a network (`--host`), it needs a password and HTTPS.
