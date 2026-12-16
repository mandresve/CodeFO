#!/bin/sh
cd "$(dirname "$0")" || exit 1; . ./llm.conf
gpus=${GPUS:-}; [ -n "$gpus" ] || gpus=all; k=0
for g in $gpus; do port=$((PORT + k))
  if curl -s "http://127.0.0.1:$port/health" | grep -q ok; then echo "model: instance $k running on :$port ($ALIAS, gpu $g)"
  else echo "model: instance $k stopped (:$port, gpu $g)"; fi
  k=$((k + 1)); done
[ -n "${SPEC:-}" ] && echo "speculation: $SPEC"
command -v nvidia-smi >/dev/null && nvidia-smi --query-gpu=index,memory.used,memory.total,utilization.gpu --format=csv,noheader | sed 's/^/gpu /'
true
