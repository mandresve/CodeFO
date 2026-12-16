#!/bin/sh
cd "$(dirname "$0")" || exit 1
if [ -f logs/llm.pid ] && kill "$(cat logs/llm.pid)" 2>/dev/null; then echo stopped; else echo "not started by CodeFO (or not running)"; fi
rm -f logs/llm.pid
