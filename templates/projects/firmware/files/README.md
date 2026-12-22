# @NAME@

@ABOUT@

```sh
sh check.sh             # the logic, tested on this computer: no board needed
sh check.sh boards      # and build it for each board of platformio.ini
pio run -e uno -t upload
pio device monitor      # the readings: T,<ms>,<value>*<sum>
```

It needs Python 3.9 or newer and a C++ compiler. Without PlatformIO on the PATH, `check.sh` installs it in `.venv`, and then `pio` is `.venv/bin/pio`.
A panel made with CodeFO's `hmi` or `webhmi` template speaks the same protocol, `docs/PROTOCOL.md`.
