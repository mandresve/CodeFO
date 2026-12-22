#!/bin/sh
# CodeFO gate for pytest: the project's environment, made when it is missing, then ruff and mypy when the project sets them up and
# they are installed, then the tests. An environment made here is outside the project, shared by the tasks with the same requirements.
set -e
py=python3
if [ -f uv.lock ] && command -v uv >/dev/null 2>&1; then py='uv run --quiet --frozen python'
elif [ -f poetry.lock ] && command -v poetry >/dev/null 2>&1; then poetry install --quiet; py='poetry run python'
elif [ -x .venv/bin/python ]; then py=.venv/bin/python
elif ls requirements*.txt >/dev/null 2>&1; then
  v="${XDG_CACHE_HOME:-$HOME/.cache}/codefo/venv-$( { python3 --version; cat requirements*.txt; } 2>&1 | cksum | cut -d' ' -f1)"
  mkdir -p "$(dirname "$v")"; n=0
  while [ ! -f "$v/ok" ]; do   # one task makes it, the others wait for it
    if mkdir "$v.lock" 2>/dev/null; then
      trap 'rmdir "$v.lock" 2>/dev/null' EXIT; rm -rf "$v"; python3 -m venv "$v"
      set --; for r in requirements*.txt; do set -- "$@" -r "$r"; done
      "$v/bin/python" -m pip install -q --disable-pip-version-check "$@"
      "$v/bin/python" -c 'import pytest' 2>/dev/null || "$v/bin/python" -m pip install -q --disable-pip-version-check pytest
      touch "$v/ok"; rmdir "$v.lock"; trap - EXIT
    else n=$((n + 1)); [ $n -lt 600 ] || { echo "gate: another run holds $v.lock (remove it if there is none)" >&2; exit 1; }; sleep 1; fi
  done
  py="$v/bin/python"
fi
has() { $py -c "import $1" 2>/dev/null; }
if [ -f ruff.toml ] || [ -f .ruff.toml ] || grep -qs '^\[tool\.ruff' pyproject.toml; then if has ruff; then $py -m ruff check .; fi; fi
if [ -f mypy.ini ] || [ -f .mypy.ini ] || grep -qs '^\[tool\.mypy' pyproject.toml; then if has mypy; then $py -m mypy .; fi; fi
if has xdist; then set -- -n "${JOBS:-2}"; else set --; fi
exec $py -m pytest -q "$@"
