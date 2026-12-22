#!/bin/sh
# Start llama-server in the background: one instance per GPU in GPUS (instance k on PORT+k, pinned to its GPU with
# CUDA_VISIBLE_DEVICES/HIP_VISIBLE_DEVICES), or a single instance on PORT when GPUS is empty. Idempotent: an
# instance that already answers is left alone, so several tools (and other projects' scripts) can share it.
cd "$(dirname "$0")" || exit 1; . ./llm.conf; mkdir -p logs
health() { curl -s "http://127.0.0.1:$1/health" | grep -q ok; }
gpus=${GPUS:-}; [ -n "$gpus" ] || gpus=all
k=0; wait_ports=""
for g in $gpus; do
  port=$((PORT + k))
  if health "$port"; then echo "instance $k already running on :$port"
  else
    [ -x "$SERVER_BIN" ] || { echo "llama-server not found at $SERVER_BIN (./build-llama.sh)"; exit 1; }
    [ -f "$MODEL" ] || { echo "model not found: $MODEL (edit llm.conf)"; exit 1; }
    if [ "$g" = all ]; then pin=""; else pin="CUDA_VISIBLE_DEVICES=$g HIP_VISIBLE_DEVICES=$g"; fi
    # shellcheck disable=SC2086
    env $pin nohup "$SERVER_BIN" --jinja --host "$HOST" --port "$port" -m "$MODEL" -a "$ALIAS" \
      -ngl 99 -np "${SLOTS:-1}" -c "$CTX" -fa on -ctk q8_0 -ctv q8_0 $EXTRA ${SPEC:-} > "logs/llm-$k.log" 2>&1 &
    echo $! > "logs/llm-$k.pid"; wait_ports="$wait_ports $k:$port"
  fi
  k=$((k + 1))
done
[ -n "$wait_ports" ] || exit 0
printf "loading"; i=0; while [ $i -lt 150 ]; do
  left=""; for kp in $wait_ports; do health "${kp#*:}" || left="$left $kp"; done
  dead=""; for kp in $left; do kill -0 "$(cat "logs/llm-${kp%%:*}.pid")" 2>/dev/null || dead=1; done; [ -z "$dead" ] || break   # it ended: do not wait for it
  [ -z "$left" ] && { echo " ready:$(for kp in $wait_ports; do printf ' :%s' "${kp#*:}"; done)"; exit 0; }
  printf .; sleep 2; i=$((i + 1)); done
for kp in $left; do echo " instance ${kp%%:*} failed, see $(pwd)/logs/llm-${kp%%:*}.log"; done; exit 1
