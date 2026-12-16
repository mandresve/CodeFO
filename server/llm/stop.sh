#!/bin/sh
# Stop every model instance CodeFO started (logs/llm-<k>.pid; logs/llm.pid from CodeFO 0.2).
cd "$(dirname "$0")" || exit 1; n=0
for f in logs/llm-*.pid logs/llm.pid; do
  [ -f "$f" ] || continue
  kill "$(cat "$f")" 2>/dev/null && n=$((n + 1)); rm -f "$f"
done
if [ $n -gt 0 ]; then echo "stopped $n instance(s)"; else echo "not started by CodeFO (or not running)"; fi
