<p align="center">
  <img src="media/banner.svg" alt="CodeFO" width="560">
</p>

<h2 align="center">User manual</h2>

<p align="center">
  <a href="#1-what-you-need-before-you-start">Before you start</a> ·
  <a href="#2-prepare-the-server">Server</a> ·
  <a href="#3-install-on-your-machine">Your machine</a> ·
  <a href="#4-your-first-project">First project</a> ·
  <a href="#5-your-first-task">First task</a> ·
  <a href="#6-daily-use">Daily use</a> ·
  <a href="#7-other-setups">Other setups</a> ·
  <a href="#8-troubleshooting">Troubleshooting</a>
</p>

---

This manual takes you from nothing to a first task written by your local model, reviewed and merged. Allow
about an hour for the server, most of it spent downloading. After that, adding a project takes five minutes.

**Words used here:**
- **Machine:** the computer where you and your AI agent work (a Mac or a Linux PC).
- **Server:** the box with the GPU and the CPUs.
- **Captain:** whoever coordinates: Claude Code, Codex or you.
- **Agent:** the local model working through an agent CLI on the server.

## 1. What you need before you start

### Hardware

| | Minimum | Reference (what CodeFO is tuned on) |
|---|---|---|
| Server GPU | NVIDIA, 12 GB VRAM (a 14B model, 32k context) | RTX 4090, 24 GB (a 27B model, 128k context) |
| Server CPUs / RAM | 8 cores / 16 GB | 32 cores / 64 GB |
| Server disk | 40 GB free (model + toolchains) | 100 GB+ |
| Network | The machine reaches the server over SSH (LAN or VPN) | Same LAN |
| Machine | macOS or Linux with a terminal | MacBook with Claude Code |

There's no GPU? See [7.4](#74-no-gpu-cpu-only-or-a-single-machine). A smaller GPU works too; tasks just need to be smaller.

### Software

**On your machine:**
- `git`, `ssh`, `scp`, `curl`;
- a POSIX shell (macOS and Linux have one);
- optionally Claude Code, to use the `/codefo` skill;
- a GitHub account if your projects live there (only your machine talks to GitHub).

**On the server:**
- Linux with `git`, `curl` and `sshd`;
- an NVIDIA driver and the CUDA toolkit;
- a C/C++ toolchain recent enough to build llama.cpp (gcc ≥ 11);
- Node.js 20+ for the agent CLI;
- your projects' own toolchains, so their tests run there.

### Accounts and access
- A user account on the server with sudo, for the one-time setup.
- Its password, needed once, to install your SSH key. CodeFO never stores it.

## 2. Prepare the server

The steps assume Rocky Linux 8. For other distributions, see [7.1](#71-another-linux-distribution).

### 2.0 Let CodeFO do it
With Linux, an NVIDIA GPU of 24 GB and its driver, CUDA, cmake and a compiler (2.1 and 2.2), CodeFO sets up the rest. The first `cfo init` (or `cfo start`) sees the GPU, suggests the
model of CodeFO's reference server and, with your yes, prepares it in the background; `--yes` counts as a yes and `--no-model` as a no. By hand: `cfo model setup`.

1. It builds the official llama.cpp for your GPU, at the exact version that was measured (`server/llm/reference.conf`), with speculative decoding: 135–153 tokens/s on an RTX 4090, 49.6 without it.
2. It downloads Qwen3.8-27B `UD-Q4_K_XL` (17.7 GB) and checks its SHA-256. If it stops, `cfo model setup` goes on from there.
3. It installs OpenCode, which drives the model, and makes the lane `local`.
4. It proves everything: a right answer, the use of tools, the speed, and a file made by OpenCode with the model.

`cfo model wait` follows it. No task goes to the model until it is proved; after that CodeFO only looks whether it answers, and starts it again if the server was restarted. What you already have (a llama-server that can do
the same, the model's file, your `llm.conf`) is used and not replaced. It needs no root and touches nothing outside `~/codefo` and `~/models`. On another GPU, `cfo model` says why it does not fit: go on with 2.1.

### 2.1 Toolchain
Copy the setup script over (or get it with `cfo server install`, step 3.3) and read it before you run it:
```sh
sh ~/codefo/setup-rocky8.sh            # git, cmake, Python 3.9, gcc-toolset-13 (+ ASan/UBSan), Node.js 20
sh ~/codefo/setup-rocky8.sh --docker   # add Docker CE + arm64 emulation, only if a project needs them
```

### 2.2 GPU driver and CUDA
1. Install the NVIDIA driver and the CUDA toolkit for your distribution from NVIDIA's site.
2. Reboot.
3. Check that it works:
```sh
nvidia-smi          # must list your GPU
nvcc --version      # must print the CUDA version
```

### 2.3 Choosing a model
Pick a coding model in GGUF format, for example from Hugging Face. Rules of thumb:

| VRAM | Model size | Quantisation | Context |
|---|---|---|---|
| 12 GB | 7–14B | Q4_K_M | 32k |
| 16 GB | 14B | Q5/Q6 | 64k |
| 24 GB | 27–32B | Q4_K_XL | 128k with a q8_0 KV cache |
| 48 GB+ | 32B at Q8, or 70B at Q4 | — | 128k |

**Choose the context before the size.** An agent reads files, test logs and its own plan, so 64k is the practical
minimum and 128k is comfortable. Prefer models trained for tool use and coding ("instruct", "coder").

Put the file in `~/models/`.

### 2.4 llama.cpp
```sh
CUDA_ARCH=89 ~/codefo/llm/build-llama.sh     # 89 = RTX 40xx, 86 = RTX 30xx, 120 = RTX 50xx
$EDITOR ~/codefo/llm/llm.conf                # MODEL=..., ALIAS=..., CTX=...
~/codefo/llm/start.sh                        # "ready on :8080"
curl -s http://127.0.0.1:8080/v1/models      # lists your ALIAS
```
The model listens on the server's localhost only, so nothing on the network can reach it without your SSH key.

### 2.5 The agent CLI
- The default is **OpenCode**: `cfo agent install opencode --on ALIAS`, then `cfo lane add local --agent opencode --local --model llama/<ALIAS of llm.conf> --servers ALIAS`. It needs no settings on the server.
- **Kilo CLI** works too. Install it by its official instructions; CodeFO expects `~/.kilo/bin/kilo`.
- For Kilo, copy `~/codefo/kilo.jsonc.example` to `~/.config/kilo/kilo.jsonc`, then set:
  - the model name: `ALIAS`;
  - the context limit: equal to `CTX`;
  - the output limit: at least 32k.
- Another CLI works too; see [7.3](#73-another-agent-cli).

## 3. Install on your machine

**The short way:** get CodeFO (3.1), then run `~/CodeFO/bin/cfo start` in your project's folder. It asks where agents run
(this machine, a server, or both), installs the SSH key with you, offers the crew it finds, and prepares the project,
with git if it has none. Enter accepts each proposal, and you can run it again at any time. Without a terminal:
`cfo start --yes --local --server you@server --crew 'opencode'`. The steps below do the same by hand.

### 3.1 Get CodeFO
```sh
git clone https://github.com/mandresve/CodeFO.git ~/CodeFO
ln -s ~/CodeFO/bin/cfo ~/.local/bin/cfo      # or any folder on your PATH
cfo help
```

### 3.2 Connect to the server
```sh
cfo setup you@server-address                    # creates ~/.ssh/id_ed25519_codefo if missing
ssh-copy-id -i ~/.ssh/id_ed25519_codefo.pub you@server-address   # asks for the password this one time
```
To use an existing key, give it as the second argument: `cfo setup you@server ~/.ssh/my_key`. The settings
live in `~/.config/codefo/config`; open it to see every option.

### 3.3 Install the model scripts and check
```sh
cfo server install     # copies the scripts to ~/codefo/ on the server (llm/, setup, kilo example)
cfo doctor
```
A healthy `cfo doctor`:
```
ssh: ok
model scripts: ok
agent CLIs: kilo
cpus: 32  memory: 46 GB free
NVIDIA GeForce RTX 4090, 21581 MiB, 24564 MiB
model: answering on :8080
```

### 3.4 Claude Code (optional)
```sh
cfo install-skill      # links ~/.claude/skills/codefo
```
After this, Claude Code knows CodeFO in every project. Say "use CodeFO for this", or run `/codefo`.

### 3.5 Update CodeFO
```sh
cfo update
```
It brings the newest version from GitHub into the folder where you cloned it, and copies its scripts to every server that has them.
**From a version before 0.11**, which has no `cfo update`, do this once (use your folder if it is not `~/CodeFO`):
```sh
cd ~/CodeFO
git checkout main      # a clone of a release (--branch v0.10.0) is on no branch
git pull --ff-only
bin/cfo update         # the servers' scripts
```
Then, in each project: `cfo deps` installs what is missing, here and on its servers. `cfo version` says which one you have, and `cfo doctor` checks the rest.

- **What stays as it was:** `~/.config/codefo` (settings, servers, lanes, history), `llm.conf`, the models, and every project with its `.codefo/`.
- **"CodeFO has changes of yours":** you edited its files. `git -C ~/CodeFO stash`, then `cfo update`; `git -C ~/CodeFO stash pop` brings them back.
- **"is not a git clone":** you downloaded a zip. Move that folder away and clone again in the same place; your settings are not in it.
- **A server that was off:** run `cfo update` again when it is back.
- **Tasks that are running** go on; the new version is used from the next command.

## 4. Your first project

Starting from an empty folder? `cfo init` asks what you want to build and gives you a project that runs, with its first tasks: [TEMPLATES.md](TEMPLATES.md).
The rest of this section is for a project that has code.

Any folder works. CodeFO stands on git (a branch per agent, the gate, the merge), so `cfo init` first puts that in order:

| What it finds | What it does |
|---|---|
| No git, or a repository without commits | offers to set it up: `main`, a `.gitignore`, a first commit |
| Secrets, files over 50 MB, repositories inside | leaves them out of that commit and tells you which; nothing is deleted |
| Work in progress | never commits it; only CodeFO's own files go in |
| Another main branch, a test command | finds them and writes `MAIN` and `TEST` |
| The same project name on the server | gives this one its own name |

Every other project command (`cfo run`, `cfo sync`…) makes the same offer when git or the setup is missing. `cfo init --yes`
takes the proposals without asking; `--test`, `--main` and `--lanes` set them. A lane that sends code to a provider is
only accepted with your yes, or with `--lanes`.

```sh
cd ~/code/my-project
cfo init
```
This creates:

| File | Edit it to |
|---|---|
| `.codefo/config` | set `TEST` (how tests run on the server), `SETUP` (toolchain), `PROTECTED` (paths agents must not touch) |
| `.codefo/check.sh` | only for Make, CMake, npm, cargo and pytest: the ready-made gate, which `TEST` runs. `cfo gate --use STACK` adds it to an older project |
| `.codefo/gate.sh` | keep it as is, or replace it. Its contract: exit 0 and a last line of `GATE: PASS` |
| `AGENTS.md` | fill in "This project": language, commands, layout, conventions, pitfalls. Keep it short |
| `.codefo/tasks/TEMPLATE.md` | nothing: copy it for each task |
| `graphify-out/` | nothing: the map of the code, once there is code. CodeFO keeps it up to date |

Example `TEST` lines:
```sh
TEST='make -j"$JOBS" test > "$WORK/test.log" 2>&1; tail -n 5 "$WORK/test.log"'          # C / C++
TEST='npm ci --silent && npm test --silent'                                              # Node
TEST='python3 -m pytest -q -n "$JOBS"'                                                   # Python + pytest-xdist
TEST='cargo test --quiet -j "$JOBS"'                                                     # Rust
```
`$WORK` is a scratch folder on the server, and `$JOBS` is the server's core count.

If you did not let `cfo init` commit and sync, do it now:
```sh
git add .codefo AGENTS.md && git commit -m "Add CodeFO"
cfo sync            # pushes main to the server's private copy
cfo gate            # optional: run the gate here once to see it work
```
Before you delegate, check that the tests really pass on the server:
```sh
cfo farm -- 'sh -c "$TEST"'      # or write the command out
```

**What it needs to run.** `cfo init` checks it on your machine and on each server, and installs what is missing or too old; `cfo deps` does it again
(on a new machine, or after adding a server), and `cfo deps --check` only says. The list is `NEEDS` in `.codefo/config`, for example `NEEDS='node 22.0, cmake 3.16'`;
when it is empty, CodeFO finds it from the files (`package.json`, `Cargo.toml`, `CMakeLists.txt`…).

| Program | How |
|---|---|
| Node and npm | the newest LTS, from nodejs.org with its SHA-256 checked, in `~/codefo/node`: no root, and it goes before another Node only for CodeFO's runs |
| pnpm, yarn | with npm, in that same folder |
| Others (Python, CMake, a compiler…) | Homebrew, apt or dnf, after your yes (`--yes` counts). On a server only if `sudo` asks for no password; if not, it tells you the command |

`--no-deps` leaves everything as it is.

### 4.1 Ponytail and Graphify
Both save the captain's tokens and are on in every project (`TOOLS` in `.codefo/config`; `TOOLS=''` or `cfo init --no-tools` turns them off).

| | What it is | Where it goes |
|---|---|---|
| [Graphify](https://github.com/Graphify-Labs/graphify) | a map of the code, for `cfo map`. Code is read on this machine, without a model | the program in `~/.config/codefo/tools` (160 MB; needs Python 3.11.5–3.14 or `uv`); the map in `graphify-out/`, committed |
| [Ponytail](https://github.com/DietrichGebert/ponytail) | a Claude Code plugin: write only the code the task needs. The crew gets its rules in its prompt | on for this project on this machine, from Claude Code's next session |

- `cfo tools` adds what is missing: in a project from before, or after cloning one on a new machine.
- Large folders of other people's code make the map bigger and less useful: list them in `.graphifyignore`, e.g. `third_party`.
- If git reports a conflict in `graphify-out/`, take either side and run any `cfo map` lookup: the map is made again from the code.

## 5. Your first task

### 5.1 Write the spec
```sh
cp .codefo/tasks/TEMPLATE.md .codefo/tasks/add-search.md
```
Fill it in. The spec is everything the agent knows, so be exact:
- **the behaviour**, with every value and edge case;
- **the exact files and line ranges** (`grep -n` them yourself);
- **a pattern to copy** (an existing function or commit);
- **the tests**, with their names and assertions;
- **what is out of scope.**

Keep it to about 200 changed lines, tests included. [docs/TASKS.md](TASKS.md) has the checklist and the mistakes to avoid. Commit
the spec.

### 5.2 Run it
```sh
cfo run add-search          # returns at once: "agent started: add-search"
cfo status add-search       # how long it has been running, and the last lines of its log
cfo wait add-search         # blocks until it ends (put it in the background)
cfo wait a b c --any        # returns at the first of them to end (a queued one counts once it runs and ends)
cfo queue a b c             # independent ones start together; a spec with "Depends on: a" waits until agent/a is merged
```
Only one agent runs at a time, because one GPU slot holds the whole context. Farm jobs can run alongside it.

### 5.3 Review and merge
```sh
cfo fetch add-search                      # report + gate result + protected paths touched
git diff main...codefo/agent/add-search   # read all of it
cfo merge add-search                      # stages the merge in your working tree
# run your FULL checks here (the server may have run a subset), fix anything, then:
git commit && git push
```
What to look for in a review:
- it matches the spec;
- the tests fail without the change;
- no invented values;
- nothing outside the task changed.

If a task fails twice, write it yourself and make the next spec smaller.

## 6. Daily use

- **Keep the GPUs busy.** Write the next spec while one runs; `cfo queue a b c` (in the background) starts each
  spec as soon as a slot frees up. Your own time goes to design and review.
- **Use the farm** for anything slow:
  ```sh
  cfo farm -- 'make -j"$JOBS" test'                            # full suite on all cores
  cfo farm --ref codefo/agent/add-search -- 'make test'        # test an agent's branch
  cfo farm --sweep 300 -j 30 -- './bin/sim --seed {i}'         # 300 seeds, failures counted
  cfo farm-get 20261216-110022                                 # copy a run's logs here
  ```
- **Use the model directly.** `cfo server tunnel` puts the model's API at `http://127.0.0.1:8080/v1` on your machine.
- **Measure.** `cfo ledger` shows every task with its duration and size. Use it to size specs.
- **Choose the agent of your local model.** `cfo lane agent local opencode` or `kilo`, at any time.
- **Rate what you review.** `cfo rate <task> good|fixed|bad "why"`; `cfo crew` shows who is good at what, and `cfo crew <task>`
  who is best for that task.
- **Maintain.**
  - After a server reboot, `cfo run` restarts the model by itself, or run `cfo server up`.
  - Nothing to clean by hand: each run removes its own leftovers (7.6). `cfo tidy --yes` also takes farm logs over 14 days old.
  - Update CodeFO with `cfo update` (3.5).
  - Update llama.cpp with `build-llama.sh`, then `restart.sh`.

## 7. Other setups

CodeFO is polished first on its author's setup: Rocky 8, an RTX 4090, llama.cpp, Kilo CLI and Claude Code. Each of
these can be replaced.

### 7.1 Another Linux distribution
Install the same pieces with your package manager:
- Ubuntu/Debian: `build-essential cmake git curl python3 nodejs`, plus the NVIDIA driver and CUDA.
- Fedora/RHEL 9: `gcc-c++ cmake git curl python3 nodejs`.

The scripts under `server/llm/` are plain shell and work as they are. `build-llama.sh` uses gcc-toolset-13 only if it
exists.

### 7.2 Another model server (Ollama, vLLM, LM Studio…)
Add these to `~/.config/codefo/config` on your machine:
```sh
LLM_MANAGED=no          # CodeFO will not start or stop the model
LLM_PORT=11434          # Ollama's port; vLLM uses 8000 by default
LLM_HEALTH=/v1/models   # any path that answers when the model is up
```
Then point your agent CLI at that endpoint and model name. `cfo doctor` reports whether the model answers.

### 7.3 Another agent CLI
In `~/.config/codefo/config` set `AGENT_CMD`, the command that runs one task unattended, and `AGENT_MATCH`, a
`pgrep -f` pattern that finds it while it runs. The prompt is in `$CFO_PROMPT`. The task file, report path and gate
are in `$CFO_TASK_FILE`, `$CFO_REPORT` and `$CFO_GATE`. These examples are untested; check the flags against each
tool's documentation:
```sh
AGENT_CMD='aider --yes-always --message "$CFO_PROMPT"';  AGENT_MATCH='[a]ider '
AGENT_CMD='opencode run "$CFO_PROMPT"';                  AGENT_MATCH='[o]pencode run'
```
The CLI must be able to edit files and run shell commands without asking for confirmation.

### 7.4 No GPU, CPU-only, or a single machine
- **CPU-only server:** llama.cpp runs without CUDA. Build it without `-DGGML_CUDA=ON` and use a small model (7B at
  Q4). Expect a few tokens per second, so give it only small tasks. The farm works fully.
- **One machine, no server:** run `cfo setup local`. Everything happens on this machine under `~/codefo/`. This is how
  the test suite runs, and it is handy to try CodeFO before you set up a server.

### 7.5 Several servers, several GPUs

Register each server with `cfo server add <alias> user@host [--gpus N]`, then describe the project's setup with
`cfo setups new <name> --servers '...'` and `cfo use <name>`. Agents go where a slot is free, and sweeps are split
over every server's CPUs. See [SERVERS.md](SERVERS.md).

### 7.6 Keeping a project tidy
**By itself, on every run.** Before and after each task and farm run, CodeFO removes from that machine what ended runs left: builds, `node_modules` and everything git ignores in a
task's worktree, build folders in `$WORK`, temporary files (each run has its own `TMPDIR`) and farm checkouts, also those of runs that were cut. Before a run it says how much it cleaned, from 1 MB.
What npm, pip and uv download is kept once per project, so that tests start fast, and deleted when it passes 2 GB (`CFO_CACHE_MB` changes that). `cfo gate`, on your machine,
removes its temporary files and the build folders that were not there before it; your own builds and `node_modules` stay. Branches, reports, logs and tasks at work are never touched.
**So a task delivers only what it commits:** a result that git ignores has to go to a file under 1 MB, or a `.log`, in `$WORK`.

**Farm runs** keep their logs and what your command left in `$WORK`, except the paths you name in `CLEAN` (`.codefo/config`). See [FARM.md](FARM.md) for that, for the build
cache (`BUILD_CACHE_GB`), and for `RESULT_CACHE`, which does not repeat what already passed. Below 10 % of free disk `cfo plan` and `cfo doctor` warn; below 3 % nothing new starts.

**When you ask.** What a project leaves behind costs space, and tokens each time somebody reads it. `cfo tidy` shows what it would do and changes nothing; `cfo tidy --yes` does it:

| What | What happens |
|---|---|
| Specs of merged tasks | one line each in `.codefo/tasks/DONE.md`, with the command to see the whole text, which git keeps |
| Folders made by builds, ignored by git and unused for 14 days | removed. `--deep`: also the recent ones, and dependencies (`node_modules`, `.venv`) |
| On the servers: what ended runs left (above) | removed now |
| On the servers: worktrees and branches of merged tasks, farm runs over 14 days old | removed. Reports stay |
| Copies made by `cfo find --get`, over 30 days old | removed |
| Documents that nothing links to, or very long | **never removed by the script:** it writes the task `tidy-docs`, the crew compacts them and you review the diff |

It never touches work that is not merged, changes that are not committed, `.env`, data, or a folder with a repository inside.

**The DNA.** `docs/DNA.md` says what the project is: what it does, for whom, its principles, what it never does and the decisions that hold. The crew cannot change it, `cfo tidy` leaves it as it is, and `cfo plan`
warns when it is not the text you accepted (`cfo dna accept`). A project without one is told so by `cfo plan`, and gets it with `cfo dna`. To protect more files from `cfo tidy`, add a regex to `.codefo/config`: `DNA='^docs/method'`.

### 7.7 Another captain
`CLAUDE.md` is written for any AI agent. Codex and other agents can follow it as it is: point them at it. A human
captain uses the same commands.

## 8. Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `ssh: FAIL` in `cfo doctor` | The key is not installed. Run `ssh-copy-id -i <key>.pub user@host`. Check that the host is reachable (VPN?) |
| `the model failed to start` | Read `~/codefo/llm/logs/llm.log` on the server. Usually the `MODEL` path is wrong, or VRAM is short (lower `CTX`) |
| `an agent is already running` | One GPU slot. Wait (`cfo status`), or `cfo stop` to end it |
| The agent ran out of context | The spec let it explore. Name files and line ranges ([TASKS.md](TASKS.md)) and raise `CTX` if you have VRAM |
| The agent ends without writing code | The output limit is too low, or it wrote code in its reasoning. Set the output limit ≥ 32k; the prompt already forbids it |
| `no branch agent/<task>` on fetch | The agent didn't push. Read `cfo log <task>`; often the gate failed and it gave up |
| `GATE: FAIL protected paths` | The agent touched a path in `PROTECTED`. Review it; never merge it without understanding why |
| Tests pass on your machine but fail on the server | A toolchain difference. Set `SETUP` in `.codefo/config`, or make the gate run a server-safe subset |
| `This folder is not under git yet` | Run `cfo init` and accept, or `cfo init --yes` |
| `task X is large and no lane here takes that` | Split it into tasks of up to ~200 lines (a task without `Size:` counts as medium), or allow a stronger lane in `LANES` |
| `FAILED, nothing delivered` | The agent ended without commits or a report, even if it said exit 0, and the automatic second try did too. Write a smaller or more exact spec, or do it yourself. `cfo log <task>` shows why |
| `the provider's limit ran out` | A free or metered lane is out of quota and no other lane in `LANES` takes the task's size (or it was run with `--lane`): run it again later, or with another `--lane` |
| `Graphify was not installed` | It needs Python 3.11.5 to 3.14, or `uv`, and a network. Install one (`brew install uv`) and run `cfo tools` |
| `nobody to run agents yet` | This machine is enough: `cfo start --local`. Without a crew `cfo plan` still gives the order of the tasks, and `cfo done <task>` marks yours |
| `git: cannot push to …` | The line says why: the key, the login, the address or the permission. Try again with `cfo git` |
| `this machine has no X, and this project needs …` | CodeFO could not install it: run `cfo deps` to see why, or the command it says. If it is in a place of its own, set `SETUP` in `.codefo/config` |
| `cfo: command not found` | The link isn't on `PATH`. Run `ln -s <CodeFO>/bin/cfo ~/.local/bin/cfo` |

## 9. Uninstall

On your machine:
```sh
rm ~/.local/bin/cfo
rm -rf ~/.config/codefo
rm ~/.claude/skills/codefo
```
On the server:
```sh
~/codefo/llm/stop.sh; rm -rf ~/codefo
```
In a project: run `claude plugin uninstall ponytail@ponytail --scope local`, delete `.codefo/`, `graphify-out/` and `AGENTS.md`, then run `git remote remove codefo`.

---

<p align="center">
  <a href="../README.md">← Back to the README</a> · Made by <b>M.A. Vélez-Guerrero</b> (<a href="https://github.com/mandresve">@mandresve</a>)
</p>
