#!/bin/sh
# Give this server its own model, the way it works on CodeFO's reference server (reference.conf), and prove that it works.
# `cfo model setup` copies and runs it; everything stays in the user's folder and nothing needs root.
#   setup.sh check       "fits GPU NAME" or "no REASON": changes nothing
#   setup.sh start PORT  do it in the background; run again after a failure, it goes on where it was
#   setup.sh state       the step it is in: "downloading 40%", "ready ...", "FAILED ..."
#   setup.sh test PORT   only prove that the model that is running works
# What is already here is used: a llama-server that can do the same, the model's file, an llm.conf with a model that exists.
export PATH="$PATH:/usr/local/cuda/bin:/opt/cuda/bin"
[ -n "${REF_SHA:-}" ] || { cd "$(dirname "$0")" || exit 1; . ./reference.conf; }

state() { printf '%s\n' "$*" > logs/setup.new && mv logs/setup.new logs/setup.state; echo "== $(date '+%H:%M:%S') $*"; }
fail() { state "FAILED $*"; rm -f logs/setup.pid; exit 1; }
gpus() { nvidia-smi --query-gpu=index,memory.total,memory.free,compute_cap,name --format=csv,noheader,nounits 2>/dev/null </dev/null | tr -d ' ' | tr ',' ' '; }
the_gpu() { gpus | awk -v v="$REF_VRAM" '$2 + 0 >= v { print; exit }'; }   # the first one that is large enough
good_server() { [ -x "$1" ] && "$1" --help 2>/dev/null </dev/null | grep -q draft-mtp && "$1" --list-devices 2>/dev/null </dev/null | grep -q CUDA; }
find_server() {   # a llama-server with CUDA and the same kind of speculation
  for b in "$HOME/llama.cpp/build/bin/llama-server" "$DIR/llama.cpp/build/bin/llama-server"; do good_server "$b" && { echo "$b"; return 0; }; done; return 1
}
size_is() { [ -f "$1" ] && [ "$(wc -c < "$1" | tr -d ' ')" = "$REF_SIZE" ]; }
find_model() {
  for m in "$HOME/models/$REF_FILE" "$HOME"/unsloth/*/"$REF_FILE" "$HOME"/models/*/"$REF_FILE"; do size_is "$m" && { echo "$m"; return 0; }; done; return 1
}
compiler() { [ -f /opt/rh/gcc-toolset-13/enable ] || { v=$(g++ -dumpversion 2>/dev/null </dev/null | cut -d. -f1); [ "${v:-0}" -ge 10 ]; }; }

check() {
  [ "$(uname -s)" = Linux ] || { echo "no the recipe is for Linux with an NVIDIA GPU"; return; }
  [ -n "$(gpus)" ] || { echo "no there is no NVIDIA GPU, or its driver does not answer (nvidia-smi)"; return; }
  # shellcheck disable=SC2046
  set -- $(the_gpu); [ $# -ge 5 ] || { echo "no its GPU has less than 24 GB, and this model was only tried with that"; return; }
  [ "$3" -ge "$REF_FREE" ] || { echo "no another program is using the GPU: $3 of $2 MiB are free"; return; }
  need=$REF_DISK; find_model >/dev/null || need=$((need + REF_SIZE / 1000000000 + 1))
  free=$(df -Pk "$HOME" | awk 'NR == 2 { printf "%d", $4 / 1000000 }')
  [ "$free" -ge "$need" ] || { echo "no it needs $need GB of disk and there are $free"; return; }
  miss=""; for c in curl git sha256sum; do command -v $c >/dev/null 2>&1 || miss="$miss $c"; done
  if ! find_server >/dev/null; then
    for c in cmake make nvcc; do command -v $c >/dev/null 2>&1 || miss="$miss $c"; done; compiler || miss="$miss g++(10+)"; fi
  [ -z "$miss" ] || { echo "no install these first (docs/MANUAL.md, 2.1 and 2.2):$miss"; return; }
  echo "fits $1 $5"
}

get_server() {
  bin=$(find_server) && { echo "llama-server: $bin"; return 0; }
  state "building llama.cpp"
  LLAMA_DIR="$DIR/llama.cpp" LLAMA_URL=$LLAMA_URL LLAMA_COMMIT=$LLAMA_COMMIT sh ./build-llama.sh || fail "building llama.cpp"
  bin="$DIR/llama.cpp/build/bin/llama-server"; good_server "$bin" || fail "the llama-server that was built does not see the GPU"
}
get_model() {
  model=$(find_model) || {
    model="$HOME/models/$REF_FILE"; mkdir -p "$HOME/models"; state "downloading 0%"
    [ ! -f "$model.part" ] || [ "$(wc -c < "$model.part" | tr -d ' ')" -le "$REF_SIZE" ] || rm -f "$model.part"
    if ! size_is "$model.part"; then
      curl -fsSL --retry 5 --retry-delay 5 -C - -o "$model.part" "$REF_URL" & dl=$!
      while kill -0 $dl 2>/dev/null; do sleep "${CFO_TICK:-5}"
        [ ! -f "$model.part" ] || state "downloading $(wc -c < "$model.part" | awk -v s="$REF_SIZE" '{ printf "%d", int($1 * 10 / s) * 10 }')%" >/dev/null; done
      wait $dl || fail "the download stopped; run it again and it goes on"
    fi
    size_is "$model.part" || fail "the download has not the size it should"
    state "checking the download"
    [ "$(sha256sum "$model.part" | cut -c1-64)" = "$REF_SHA" ] || { rm -f "$model.part"; fail "the download is not the file it should be (SHA-256): removed"; }
    mv "$model.part" "$model"; }
}
write_conf() {   # write_conf CTX SPEC
  # shellcheck disable=SC2046
  set -- "$1" "$2" $(the_gpu); g=""; [ "$(gpus | wc -l)" -le 1 ] || g=$3
  { echo "# CodeFO local model settings, by cfo model setup. Edit, then ./restart.sh; llm.conf.example explains each line."
    printf 'MODEL="%s"\nALIAS="%s"\nHOST="127.0.0.1"\nPORT="%s"\nCTX="%s"\nSLOTS="1"\nSERVER_BIN="%s"\nGPUS="%s"\n' "$model" "$REF_ALIAS" "$PORT" "$1" "$bin" "$g"
    printf 'EXTRA="--temp 0.6 --top-p 0.95 --top-k 20 --min-p 0.0"\nSPEC="%s"\n' "$2"; } > llm.conf
}
own_conf() { [ -f llm.conf ] || return 1; m=$( . ./llm.conf; [ ! -x "$SERVER_BIN" ] || printf %s "$MODEL" ); [ -n "$m" ] && [ -f "$m" ]; }   # somebody set it up already

ask() { curl -s -m "$1" "http://127.0.0.1:$PORT/v1/chat/completions" -H 'Content-Type: application/json' -d "$2"; }
prove() {   # an answer that is right, a tool used, the speed, and a file made by the agent. Sets SPEED, or WRONG and 1
  curl -s -m 10 "http://127.0.0.1:$PORT/health" | grep -q ok || { WRONG="it does not answer on :$PORT"; return 1; }
  off='"temperature":0,"chat_template_kwargs":{"enable_thinking":false}'
  ask 180 "{\"messages\":[{\"role\":\"user\",\"content\":\"What is 17 * 23? Answer with the number only.\"}],\"max_tokens\":20,$off}" | grep -q '"content": *"[^"]*391' ||
    { WRONG="it does not answer a simple question well"; return 1; }
  ask 180 "{\"messages\":[{\"role\":\"user\",\"content\":\"Save the word ready in the file a.txt with the tool.\"}],\"max_tokens\":200,$off,\"tools\":[{\"type\":\"function\",\"function\":{\"name\":\"write_file\",\"description\":\"Write a file\",\"parameters\":{\"type\":\"object\",\"properties\":{\"path\":{\"type\":\"string\"},\"text\":{\"type\":\"string\"}},\"required\":[\"path\",\"text\"]}}}]}" |
    grep '"tool_calls"' | grep -q write_file || { WRONG="it does not use tools, which an agent needs"; return 1; }
  SPEED=$(ask 300 "{\"messages\":[{\"role\":\"user\",\"content\":\"Write a C++17 function that returns the primes below n with a sieve, and five tests for it. Only code.\"}],\"max_tokens\":500,$off}" |
    grep -o '"predicted_per_second": *[0-9]*' | head -1 | tr -cd 0-9)
  [ "${SPEED:-0}" -gt 0 ] || { WRONG="its speed could not be measured"; return 1; }
  oc="$DIR/../opencode/bin/opencode"; [ -x "$oc" ] || return 0
  t=$(mktemp -d); alias=$(curl -s -m 10 "http://127.0.0.1:$PORT/v1/models" | grep -o '"id": *"[^"]*"' | head -1 | cut -d'"' -f4)
  ( cd "$t" && git init -q && OPENCODE_CONFIG_CONTENT="{\"provider\":{\"llama\":{\"npm\":\"@ai-sdk/openai-compatible\",\"options\":{\"baseURL\":\"http://127.0.0.1:$PORT/v1\",\"apiKey\":\"none\"},\"models\":{\"$alias\":{\"name\":\"$alias\",\"limit\":{\"context\":65536,\"output\":8192}}}}}}" \
    timeout 600 "$oc" run --standalone --auto --title setup -m "llama/$alias" "Create the file ready.txt in this folder. Its only content is the word ready. Do nothing else." </dev/null )
  if grep -q ready "$t/ready.txt" 2>/dev/null; then rm -rf "$t"; else rm -rf "$t"; WRONG="the model answers, but OpenCode could not make a file with it"; return 1; fi
}
proved() { . ./llm.conf; printf '%s, %s tokens/s, context %s, proved on %s\n' "$ALIAS" "$SPEED" "$CTX" "$(date +%Y-%m-%d)" > ready; state "ready $(cat ready)"; }

run() {
  state "checking this server"; rm -f ready
  if curl -s -m 5 "http://127.0.0.1:$PORT/health" | grep -q ok; then echo "a model answers already on :$PORT"
  elif own_conf; then state "starting the model"; ./start.sh || fail "the model of your llm.conf did not start: $DIR/logs/llm-0.log"
  else
    c=$(check); case "$c" in fits*) ;; *) fail "${c#no }" ;; esac
    get_server; get_model
    [ ! -f llm.conf ] || cp llm.conf "llm.conf.before-setup"
    # The whole recipe first. A GPU that also draws the screen may not have room for all of it: then a little less, and it says so.
    ok=0
    for try in "$REF_CTX|$REF_SPEC" "$REF_CTX|--spec-type ngram-mod" "65536|--spec-type ngram-mod"; do
      write_conf "${try%%|*}" "${try#*|}"; state "starting the model"
      ./start.sh && { ok=1; break; }; ./stop.sh; sleep "${CFO_TICK:-5}"
    done
    [ $ok = 1 ] || fail "the model did not start: $DIR/logs/llm-0.log"
  fi
  if [ ! -x ../opencode/bin/opencode ] && [ -f ../opencode.sh ]; then state "installing OpenCode"; sh ../opencode.sh "$DIR/../opencode" || fail "installing OpenCode"; fi
  state "testing the model"; prove || fail "$WRONG"
  proved; rm -f logs/setup.pid
}

DIR=$(pwd); PORT=${2:-8080}
case "${1:-}" in
  check) check ;;
  start) mkdir -p logs; if [ -f logs/setup.pid ] && kill -0 "$(cat logs/setup.pid)" 2>/dev/null; then echo "already at it: $(cat logs/setup.state)"; exit 0; fi
    state "starting" >/dev/null; nohup sh ./setup.sh run "$PORT" > logs/setup.log 2>&1 < /dev/null & echo $! > logs/setup.pid ;;
  run) run ;;
  state) [ -f logs/setup.state ] || exit 0
    if [ -f logs/setup.pid ] && ! kill -0 "$(cat logs/setup.pid)" 2>/dev/null; then echo "FAILED it stopped while $(cat logs/setup.state); run it again and it goes on"; else cat logs/setup.state; fi ;;
  test) mkdir -p logs; if prove; then proved >/dev/null; cat ready; else echo "FAILED $WRONG"; exit 1; fi ;;
  *) echo "usage: setup.sh check|start PORT|state|test PORT" >&2; exit 2 ;;
esac
