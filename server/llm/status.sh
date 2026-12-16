#!/bin/sh
cd "$(dirname "$0")" || exit 1; . ./llm.conf
curl -s "http://127.0.0.1:$PORT/health" | grep -q ok && echo "model: running on :$PORT ($ALIAS)" || echo "model: stopped"
command -v nvidia-smi >/dev/null && nvidia-smi --query-gpu=memory.used,memory.total,utilization.gpu --format=csv,noheader | sed 's/^/gpu: /'
