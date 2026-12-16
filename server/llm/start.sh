#!/bin/sh
# Start llama-server in the background (CUDA). Idempotent: does nothing when a server already answers on PORT,
# so several tools (and other projects' scripts) can share one model.
cd "$(dirname "$0")" || exit 1; . ./llm.conf; mkdir -p logs
if curl -s "http://127.0.0.1:$PORT/health" | grep -q ok; then echo "already running on :$PORT"; exit 0; fi
[ -x "$SERVER_BIN" ] || { echo "llama-server not found at $SERVER_BIN (./build-llama.sh)"; exit 1; }
[ -f "$MODEL" ] || { echo "model not found: $MODEL (edit llm.conf)"; exit 1; }
# shellcheck disable=SC2086
nohup "$SERVER_BIN" --jinja --host "$HOST" --port "$PORT" -m "$MODEL" -a "$ALIAS" \
  -ngl 99 -np "${SLOTS:-1}" -c "$CTX" -fa on -ctk q8_0 -ctv q8_0 $EXTRA > logs/llm.log 2>&1 &
echo $! > logs/llm.pid
printf "loading"; i=0; while [ $i -lt 120 ]; do
  curl -s "http://127.0.0.1:$PORT/health" | grep -q ok && { echo " ready on :$PORT"; exit 0; }
  printf .; sleep 2; i=$((i + 1)); done
echo " failed, see $(pwd)/logs/llm.log"; exit 1
