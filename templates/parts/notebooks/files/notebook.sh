#!/bin/sh
# Jupyter in the project's own .venv.
#   sh notebook.sh                 open JupyterLab
#   sh notebook.sh run FILE...     run from top to bottom; the result, with its figures, goes to out/notebooks/ as HTML
#   sh notebook.sh clean           take the outputs out of every notebook, before a commit
set -e
cd "$(dirname "$0")"
[ -f .venv/ok ] || sh check.sh >/dev/null || [ -f .venv/ok ]
if [ ! -f .venv/ok-notebooks ] || [ .venv/ok -nt .venv/ok-notebooks ]; then
  .venv/bin/python -m pip install -q --disable-pip-version-check 'jupyterlab>=4,<5' 'nbconvert>=7,<8'
  touch .venv/ok-notebooks
fi
PYTHONPATH=$PWD; export PYTHONPATH
case "${1:-open}" in
  open) exec .venv/bin/python -m jupyterlab notebooks ;;
  run) shift; [ $# -gt 0 ] || { echo "usage: sh notebook.sh run FILE..." >&2; exit 2; }
    exec .venv/bin/python -m nbconvert --to html --execute --output-dir out/notebooks "$@" ;;
  clean) exec .venv/bin/python -m nbconvert --clear-output --inplace notebooks/*.ipynb ;;
  *) echo "usage: sh notebook.sh [run FILE... | clean]" >&2; exit 2 ;;
esac
