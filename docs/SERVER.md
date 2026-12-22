# Setting up a CodeFO server

Reference: Rocky Linux 8 x86_64, an NVIDIA RTX 4090 (24 GB), 32 CPUs and 62 GB of RAM. Other Linux distributions
work the same way with their own package names.

## 1. Access from your machine
```sh
cfo setup user@server          # creates ~/.ssh/id_ed25519_codefo if missing and saves the machine config
ssh-copy-id -i ~/.ssh/id_ed25519_codefo.pub user@server   # asks for the password once; it is never stored
cfo server install             # copies server/llm/* to ~/codefo/llm and the setup script to ~/codefo/
```
To reuse an existing key, run `cfo setup user@server ~/.ssh/<key>`.

## 2. Toolchain (on the server)
```sh
sh ~/codefo/setup-rocky8.sh            # git, cmake, Python 3.9, gcc-toolset-13 (+ASan/UBSan), Node 20
sh ~/codefo/setup-rocky8.sh --docker   # also Docker CE and arm64 emulation, if projects need them
```
Rocky's own gcc 8 is too old for C++17 projects and for llama.cpp. Projects put `. /opt/rh/gcc-toolset-13/enable`
in their `SETUP`.

## 3. The model
`cfo model setup` does this whole part, and part 4, on a server with an NVIDIA GPU of 24 GB ([MANUAL.md](MANUAL.md), 2.0). By hand:

1. Install the NVIDIA driver and the CUDA toolkit, then check that `nvidia-smi` works.
2. Download a GGUF coding model into `~/models`. The reference is Qwen3.8-27B `UD-Q4_K_XL`, about 17 GB.
   - With 24 GB of VRAM, a model of 27–32B at Q4 with a 128k context and a q8_0 KV cache fits in about 21.5 GB.
   - Smaller GPUs: use a 14B model, or a 64k context.
3. Build the server and start the model:
   ```sh
   ~/codefo/llm/build-llama.sh
   $EDITOR ~/codefo/llm/llm.conf
   ~/codefo/llm/start.sh
   ```
   - `build-llama.sh` builds llama-server with CUDA. `CUDA_ARCH=89` is for RTX 40xx.
   - In `llm.conf`, set `MODEL`, `ALIAS` and `CTX`.
   - Several GPUs: set `GPUS="0 1"` for one model instance per GPU (on `PORT`, `PORT+1`, …), and register the server
     with as many: `cfo server add <alias> user@host --gpus 2` ([SERVERS.md](SERVERS.md)).
   - `start.sh` keeps the server on localhost only.
4. If another tool already serves a model on the same port, `start.sh` leaves it running and uses it.
5. **Speed: speculative decoding.** Set `SPEC` in `llm.conf`, run `./restart.sh`, then `cfo server bench` (tokens/s,
   draft acceptance, a hash per answer).
   - The model checks every drafted token, so the text is its own. Only near ties can fall the other way:
     `BENCH_SAVE=/tmp/b python3 ~/codefo/llm/bench.py` keeps the answers to diff.
   - A model with its own multi-token head (GGUF `*.nextn_predict_layers` > 0, e.g. Qwen3.5 and later) drafts with
     `draft-mtp`. `ngram-mod` reuses text already in the context, which suits an agent's edits and rewrites.
   - Reference (RTX 4090, Qwen3.8-27B Q4): `--spec-type draft-mtp,ngram-mod` takes 49.6 tok/s to 135–153 (~3×),
     with ~1 GB more VRAM.

## 4. The agent CLI
- Install the Kilo CLI by following its official instructions. CodeFO runs `~/.kilo/bin/kilo run --auto`.
- Copy `server/kilo/kilo.jsonc.example` to `~/.config/kilo/kilo.jsonc`.
  - The context limit must equal `CTX`, and the output limit should be at least 32k.
  - Edit and bash are allowed; web fetching is denied.
- Another agent CLI works too if it runs unattended from one prompt. Set `AGENT_CMD` in `~/.config/codefo/config`
  on your machine. The command must read the prompt from `"$CFO_PROMPT"`.

## 5. Check
Run `cfo doctor` from your machine. It checks ssh, the model scripts, the agent CLI, the CPUs, the GPU and whether
the model is running.

## Maintenance
- After a reboot the model is stopped. `cfo run` starts it, or you can run `cfo server up`.
- To update llama.cpp, run `~/codefo/llm/build-llama.sh`, then `~/codefo/llm/restart.sh`.
- Old farm runs pile up in `~/codefo/projects/*/farm/`. Delete them when you no longer need them.
