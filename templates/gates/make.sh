#!/bin/sh
# CodeFO gate for Make: `make lint` when the project has it, then `make test`. JOBS is exported for the Makefile to use.
set -e
JOBS=${JOBS:-2}; export JOBS
f=Makefile; [ -f "$f" ] || f=makefile
if grep -q '^lint:' "$f"; then make lint; fi
make test
