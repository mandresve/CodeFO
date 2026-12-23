#!/bin/sh
# cfo model: suggested only where it fits, set up in the background, proved, and used only afterwards. A throwaway HOME, a local "server"
# with a fake GPU, compiler and llama-server; the model is a small file. No network.
#   sh tests/test_model.sh
set -u
SRC=$(cd "$(dirname "$0")/.." && pwd)
T=$(cd "$(mktemp -d "${TMPDIR:-/tmp}/cfo-model.XXXXXX")" && pwd -P)
trap 'sh "$T/home/codefo/llm/stop.sh" >/dev/null 2>&1; rm -rf "$T"' EXIT
unset LC_ALL LC_MESSAGES LANG CFO_NO_MODEL
mkdir -p "$T/cfo" "$T/bin" "$T/home"; cp -R "$SRC/bin" "$SRC/server" "$SRC/templates" "$SRC/skills" "$SRC/VERSION" "$SRC/CLAUDE.md" "$T/cfo/"; CFO="$T/cfo/bin/cfo"
export CFO_NO_DEPS=1   # nothing is installed by the tests
export HOME="$T/home" CODEFO_CONFIG_DIR="$T/home/.config/codefo" GIT_CONFIG_NOSYSTEM=1 CFO_INTERACTIVE=no CFO_TOOLS='' CFO_TICK=1 JOBS=1 TT="$T"
PORT=$((20000 + $$ % 20000)); export PATH="$T/bin:/usr/bin:/bin:/usr/sbin:/sbin" CFO_SYSTEM_BIN=/nonexistent
git config --global user.name tester; git config --global user.email tester@example.invalid
pass=0; fail=0
check() { if eval "$2"; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL: $1"; fi; }
fake() { cat > "$T/bin/$1"; chmod +x "$T/bin/$1"; }

# ---- the fakes ----
fake uname <<'E'
#!/bin/sh
case "${1:-}" in -m) echo x86_64 ;; *) echo Linux ;; esac
E
fake nvidia-smi <<'E'
#!/bin/sh
[ -f "$TT/gpu" ] || exit 9
IFS=, read -r name total free < "$TT/gpu"
case "$*" in *index,memory.total*) echo "0, $total, $free, 8.9, $name" ;; *compute_cap*) echo 8.9 ;; *) echo "$name, $((total - free)) MiB, $total MiB" ;; esac
E
fake df <<'E'
#!/bin/sh
echo "Filesystem 1024-blocks Used Available Capacity Mounted"; echo "/dev/x 900000000 1 $(cat "$TT/disk") 1% /"
E
fake g++ <<'E'
#!/bin/sh
echo 13
E
fake nvcc <<'E'
#!/bin/sh
E
fake timeout <<'E'
#!/bin/sh
shift; exec "$@"
E
fake sha256sum <<'E'
#!/bin/sh
exec shasum -a 256 "$@"
E
[ ! -x /usr/bin/sha256sum ] || rm "$T/bin/sha256sum"
fake cmake <<'E'
#!/bin/sh
echo "$*" >> "$TT/cmake.log"
[ "$1" = --build ] || exit 0
[ ! -f "$TT/nobuild" ] || exit 1
mkdir -p build/bin; cp "$TT/llama-server" build/bin/llama-server; chmod +x build/bin/llama-server
E
cat > "$T/llama-server" <<'E'
#!/usr/bin/python3
import http.server, json, os, sys
a, t = sys.argv, os.environ["TT"]
if "--help" in a: print("--spec-type draft-mtp,ngram-mod"); sys.exit()
if "--list-devices" in a: print("CUDA0: fake"); sys.exit()
open(t + "/server.log", "a").write(" ".join(a) + "\n")
if os.path.exists(t + "/oom") and "draft-mtp,ngram-mod" in a: sys.exit("out of memory")
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *x): pass
    def out(self, o):
        b = json.dumps(o).encode(); self.send_response(200); self.send_header("Content-Length", str(len(b))); self.end_headers(); self.wfile.write(b)
    def do_GET(self):
        self.out({"status": "ok"} if self.path == "/health" else {"data": [{"id": a[a.index("-a") + 1]}]})
    def do_POST(self):
        q = json.loads(self.rfile.read(int(self.headers["Content-Length"]))); m = {"content": "391"}
        if "tools" in q and not os.path.exists(t + "/notools"): m = {"content": None, "tool_calls": [{"function": {"name": "write_file"}}]}
        self.out({"choices": [{"message": m}], "timings": {"predicted_per_second": 142.7}})
http.server.ThreadingHTTPServer(("127.0.0.1", int(a[a.index("--port") + 1])), H).serve_forever()
E
mkdir -p "$T/pack/package/bin" "$T/reg/@opencode/cli-linux-x64-baseline"
cat > "$T/pack/package/bin/opencode" <<'E'
#!/bin/sh
[ "$1" = run ] || { echo "opencode v2.6.4"; exit; }
[ -f "$TT/lazy" ] || echo ready > ready.txt
echo "$*" >> "$TT/opencode.log"
E
tar czf "$T/reg/p.tgz" -C "$T/pack" package
printf '{"dist":{"tarball":"file://%s/reg/p.tgz","integrity":"sha512-%s"}}' "$T" "$(openssl dgst -sha512 -binary "$T/reg/p.tgz" | openssl base64 -A)" > "$T/reg/@opencode/cli-linux-x64-baseline/latest"
cp -R "$T/reg/@opencode/cli-linux-x64-baseline" "$T/reg/@opencode/cli-linux-x64"   # with avx2 and without
export CFO_NPM_REGISTRY="file://$T/reg"
git init -q "$T/llama"; echo x > "$T/llama/x"; git -C "$T/llama" add x; git -C "$T/llama" commit -qm one; one=$(git -C "$T/llama" rev-parse HEAD); echo y > "$T/llama/x"; git -C "$T/llama" commit -qam two; git -C "$T/llama" config uploadpack.allowAnySHA1InWant true
head -c 300000 /dev/zero | tr '\0' m > "$T/the.gguf"
ref() { sed -i.bak "s|^$1=.*|$1=$2|" "$T/cfo/server/llm/reference.conf"; }
ref REF_URL "file://$T/the.gguf"; ref REF_SIZE 300000; ref REF_SHA "$( (shasum -a 256 "$T/the.gguf" 2>/dev/null || sha256sum "$T/the.gguf") | cut -c1-64)"; ref LLAMA_URL "file://$T/llama"; ref LLAMA_COMMIT "$one"
L="$HOME/codefo/llm"; big="NVIDIA GeForce RTX 4090,24564,24100"
new() { mkdir -p "$T/$1"; cd "$T/$1" || exit 1; echo 'test:' > Makefile; }
echo 100000000 > "$T/disk"; "$CFO" server add gpu local --port $PORT >/dev/null

# ---- where it does not fit nothing happens ----
"$CFO" model > "$T/o" 2>&1; check "no GPU: it points to a crew without one" 'grep -q "cfo start --local" "$T/o"'
for c in "RTX 4060,8188,8000|less than 24 GB" "RTX 4090,24564,9000|another program is using the GPU"; do echo "${c%%|*}" > "$T/gpu"
  check "it says why not: ${c#*|}" '"$CFO" model 2>&1 | grep -q "${c#*|}" && ! "$CFO" model setup >/dev/null 2>&1 && [ ! -e "$L/logs/setup.state" ]'; done
echo "$big" > "$T/gpu"; echo 1000000 > "$T/disk"
check "it says why not: the disk" '"$CFO" model 2>&1 | grep -q "GB of disk"'; echo 100000000 > "$T/disk"; mv "$T/bin/nvcc" "$T/nvcc"
check "it names what is missing to build" '[ -x /usr/local/cuda/bin/nvcc ] || [ -x /opt/cuda/bin/nvcc ] || "$CFO" model 2>&1 | grep -q "install these first.*nvcc"'; mv "$T/nvcc" "$T/bin/nvcc"
check "a server like the reference gets the suggestion, from doctor too" '"$CFO" model | grep -q "RTX4090 fits Qwen3.8.*cfo model setup" && "$CFO" doctor 2>&1 | grep -q "its model: .*cfo model setup" && [ ! -e "$L" ]'
new quiet; "$CFO" init --yes --no-model > "$T/o" 2>&1; check "--no-model leaves the server alone" '[ ! -e "$L/logs/setup.state" ]'
new asked; git init -q; git add -A; git commit -qm one; "$CFO" init > "$T/o" 2>&1; check "without a yes it only suggests" 'grep -q "cfo model setup --on gpu" "$T/o" && [ ! -e "$L/logs/setup.state" ]'

# ---- init sets it up, and tasks wait ----
touch "$T/nobuild"; new shop; "$CFO" init --yes > "$T/o" 2>&1
check "init starts it and goes on; its lane is OpenCode with the local model" 'grep -q "cfo model wait" "$T/o" && grep -q "^AGENT=opencode" "$CODEFO_CONFIG_DIR/lanes/local.conf" && grep -q "^MODEL=.llama/qwen3.8-27b" "$CODEFO_CONFIG_DIR/lanes/local.conf" && grep -q "^LANES=.local" .codefo/config'
check "wait says that it failed, where, and how to go on" '! "$CFO" model wait > "$T/o" 2>&1 && grep -q "FAILED building llama.cpp" "$T/o" && grep -q "cfo model setup --on gpu" "$T/o"'
printf '# Task `t`: x\n\nSize: small\n' > .codefo/tasks/t.md; git add -A; git commit -qm t
check "no task goes to a model that is not proved, and plan says why" '! "$CFO" run t > "$T/o" 2>&1 && "$CFO" plan 2>/dev/null | grep -q "model of gpu: FAILED"'
rm "$T/nobuild"; mkdir -p "$HOME/models"; head -c 100000 "$T/the.gguf" > "$HOME/models/Qwen3.8-27B-UD-Q4_K_XL.gguf.part"
"$CFO" model setup > "$T/o" 2>&1; "$CFO" model wait > "$T/o" 2>&1; rc=$?
check "run again it goes on to the end and is proved" '[ $rc = 0 ] && grep -q "ready qwen3.8-27b, 142 tokens/s, context 131072" "$T/o" && cmp -s "$T/the.gguf" "$HOME/models/Qwen3.8-27B-UD-Q4_K_XL.gguf"'
check "exactly the commit that was measured, for this GPU, at full speed" '[ "$(git -C "$L/llama.cpp" rev-parse HEAD)" = "$one" ] && grep -q "CUDA_ARCHITECTURES=89" "$T/cmake.log" && tail -1 "$T/server.log" | grep -q -- "-c 131072 .*--spec-type draft-mtp,ngram-mod" && tail -1 "$T/server.log" | grep -q -- "--host 127.0.0.1"'
check "OpenCode was installed and made a file with it" 'grep -q "llama/qwen3.8-27b" "$T/opencode.log"'
check "now tasks go to it" '"$CFO" run t > "$T/o" 2>&1; grep -q "agent started: t on gpu, lane local" "$T/o"'
"$CFO" wait t --poll 1 >/dev/null 2>&1; n=$(wc -l < "$T/opencode.log"); new second; "$CFO" init --yes > "$T/o" 2>&1
check "another project only looks whether it answers" '! grep -qi "testing the model\|cfo model wait" "$T/o" && [ "$(wc -l < "$T/opencode.log")" = "$n" ]'
sh "$L/stop.sh" >/dev/null; n=$(wc -l < "$T/cmake.log"); cp ../shop/.codefo/tasks/t.md .codefo/tasks/; git add -A; git commit -qm t
check "a model that stopped is started again by the next task, without a new setup" '"$CFO" run t > "$T/o" 2>&1; curl -s "http://127.0.0.1:$PORT/health" | grep -q ok && [ "$(wc -l < "$T/cmake.log")" = "$n" ]'
"$CFO" wait t --poll 1 >/dev/null 2>&1

# ---- one that was there already, and what goes wrong ----
rm "$L/ready"; new third; "$CFO" init --yes > "$T/o" 2>&1; check "a model that was there is proved once" 'grep -q "testing the model that gpu has (once): qwen3.8-27b, 142" "$T/o" && [ -f "$L/ready" ]'
touch "$T/notools"; check "a model that cannot use tools is not good" '! "$CFO" model test > "$T/o" 2>&1 && grep -q "does not use tools" "$T/o"'; rm "$T/notools"
touch "$T/lazy"; check "nor one that OpenCode cannot work with" '! "$CFO" model test > "$T/o" 2>&1 && grep -q "OpenCode could not" "$T/o"'; rm "$T/lazy"
sh "$L/stop.sh" >/dev/null; sleep 1; echo '# mine' >> "$L/llm.conf"; "$CFO" model setup >/dev/null 2>&1; "$CFO" model wait >/dev/null 2>&1
check "settings that work are not written again" 'grep -q "# mine" "$L/llm.conf"'
sh "$L/stop.sh" >/dev/null; sleep 1; rm "$L/llm.conf"; touch "$T/oom"; "$CFO" model setup >/dev/null 2>&1; "$CFO" model wait > "$T/o" 2>&1
check "without room for all of it, a little less" 'grep -q "ready" "$T/o" && grep -q "^SPEC=\"--spec-type ngram-mod\"" "$L/llm.conf" && grep -q "^CTX=\"131072\"" "$L/llm.conf"'
sh "$L/stop.sh" >/dev/null; sleep 1; rm "$T/oom" "$L/llm.conf" "$HOME/models/"*.gguf; ref REF_SHA "$(printf '%064d' 0)"; "$CFO" model setup >/dev/null 2>&1; "$CFO" model wait > "$T/o" 2>&1
check "a file that is not the one it should be is thrown away" 'grep -q "FAILED the download is not the file" "$T/o" && [ -z "$(ls "$HOME/models")" ]'

echo "cfo model tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
