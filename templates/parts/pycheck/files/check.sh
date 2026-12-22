#!/bin/sh
# Install what requirements.txt says, when it changed, in .venv; then the tests. Arguments go to pytest: sh check.sh tests/test_x.py
# Another Python: PYTHON=python3.12 sh check.sh
set -e
cd "$(dirname "$0")"
if [ ! -f .venv/ok ] || [ requirements.txt -nt .venv/ok ]; then
  rm -rf .venv
  "${PYTHON:-python3}" -m venv .venv 2>/dev/null || { rm -rf .venv; command -v uv >/dev/null && uv venv -q --seed .venv; } ||
    { echo "check.sh: this Python cannot make environments (Debian, Ubuntu: apt install python3-venv)" >&2; exit 1; }
  .venv/bin/python -m pip install -q --disable-pip-version-check -r requirements.txt
  touch .venv/ok
fi
exec .venv/bin/python -m pytest -q "$@"
