#!/bin/sh
# The logic, tested on this computer. With `boards` it also builds the firmware of each board (the first time it downloads the compilers).
# PlatformIO is the one on the PATH, or it is installed here in .venv. Another Python: PYTHON=python3.12 sh check.sh
set -e
cd "$(dirname "$0")"
if command -v pio >/dev/null 2>&1; then pio=pio
else
  pio=.venv/bin/pio
  if [ ! -f .venv/ok ] || [ requirements.txt -nt .venv/ok ]; then
    rm -rf .venv
    "${PYTHON:-python3}" -m venv .venv 2>/dev/null || { rm -rf .venv; command -v uv >/dev/null && uv venv -q --seed .venv; } ||
      { echo "check.sh: this Python cannot make environments (Debian, Ubuntu: apt install python3-venv)" >&2; exit 1; }
    .venv/bin/python -m pip install -q --disable-pip-version-check -r requirements.txt
    touch .venv/ok
  fi
fi
"$pio" test -e native
[ "${1:-}" != boards ] || "$pio" run -e uno -e bluepill -e nucleo_f446re
