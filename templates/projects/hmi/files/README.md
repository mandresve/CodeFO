# @NAME@

@ABOUT@

```sh
sh check.sh                # the tests, without a screen nor a board
.venv/bin/python -m app    # the panel, for now with a simulated board
```

It needs Python 3.9 or newer; the first `sh check.sh` downloads Qt. On Linux your user must be in the group `dialout` to open a serial port.
A board with the firmware of CodeFO's `firmware` template speaks the same protocol, `docs/PROTOCOL.md`.
