# @NAME@

@ABOUT@

```sh
sh check.sh                                                  # the tests, without a board
.venv/bin/python -m app                                      # BrainFlow's synthetic board
.venv/bin/python -m app --board cyton --port /dev/ttyUSB0    # a real one
sh notebook.sh                                               # explore, with JupyterLab
```

It needs Python 3.9 or newer. The port of the dongle is `/dev/cu.usbserial-*` on macOS and `/dev/ttyUSB0` on Linux, where your user must be in the group `dialout`. Close the OpenBCI
GUI first: only one program can use the board.

How the electrodes go, and the safety of the person: `docs/MONTAGE.md`. The question and the results: `docs/STUDY.md`. It is research, not a medical device.
