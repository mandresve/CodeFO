<p align="center">
  <img src="docs/media/banner.svg" alt="CodeFO — Code First Officer" width="820">
</p>

<h3 align="center">Your AI captain plans. A crew of agents writes the code. Idle CPUs run the tests.</h3>

<p align="center">
  <img src="https://img.shields.io/badge/POSIX-sh-1f6feb?style=flat-square" alt="POSIX sh">
  <img src="https://img.shields.io/badge/macOS%20%C2%B7%20Linux-supported-2ea043?style=flat-square" alt="macOS and Linux">
  <img src="https://img.shields.io/badge/local%20LLM-llama.cpp%20%C2%B7%20Ollama%20%C2%B7%20LM%20Studio-b06bff?style=flat-square" alt="Local LLM">
  <img src="https://img.shields.io/badge/crew-Kilo%20%C2%B7%20Codex%20%C2%B7%20Claude%20Code-f0a020?style=flat-square" alt="Crew agents">
  <img src="https://img.shields.io/badge/tests-400%2B%20passing-2ea043?style=flat-square" alt="Tests">
  <img src="https://img.shields.io/badge/version-0.12.0-555?style=flat-square" alt="Version">
</p>

<p align="center">
  <a href="docs/MANUAL.md"><b>User manual</b></a> ·
  <a href="#-quick-start"><b>Quick start</b></a> ·
  <a href="CLAUDE.md">For AI agents</a> ·
  <a href="docs/TEMPLATES.md">New projects</a> ·
  <a href="docs/TASKS.md">Writing tasks</a> ·
  <a href="docs/FARM.md">The CPU farm</a> ·
  <a href="docs/LESSONS.md">Lessons</a>
</p>

---

**CodeFO** (*Code First Officer*) turns a spare GPU box, or the machine you already work on, into a crew for your
AI coding agent.

The agent on your machine (Claude Code, Codex, or you) is the **captain**. It designs, writes precise task specs,
reviews and merges. CodeFO hands each task to a **crew member** in a *lane*: a local model on your server, Codex or
Claude Code on your own machine, or a model you serve locally with Ollama or LM Studio. Each writes the code and
the tests on its own branch, and the work must pass a gate before the captain sees it. Meanwhile the server's
**idle CPUs** run your builds, test suites and sweeps of hundreds of seeds.

> **Why?** Frontier-model tokens are your scarcest resource. Typing boilerplate, wiring data, adding tests and
> waiting for builds don't need them. Spend them on judgement, and let your own hardware do the rest.

> **The golden rule.** The captain saves as many tokens as it can; the crew does the heavy work. It never changes, and every
> feature of CodeFO has to serve it.

<table>
<tr>
<td width="33%" valign="top">

### 🧠 Delegate code
`cfo run <task>` sends a written spec to the best free lane for it: Qwen 27B on an RTX 4090, Codex on your laptop, an
API model. It codes on `agent/<task>`, passes the gate, pushes the branch and writes a report.

</td>
<td width="33%" valign="top">

### ⚙️ Use every core
`cfo farm -- 'make -j"$JOBS" test'` runs on 32 cores instead of your laptop's. Use
`cfo farm --sweep 500 -- './sim --seed {i}'` to fan out property checks and simulations.

</td>
<td width="33%" valign="top">

### 🛡️ Stay in command
Nothing reaches `main` unreviewed. The gate protects your paths. The server has no GitHub access. No
password is ever stored. Only the captain merges.

</td>
</tr>
</table>

## ✨ How it works

```mermaid
flowchart LR
    subgraph You["💻 Your machine — the captain"]
        A["✍️ Spec<br/>.codefo/tasks/id.md"] --> B["cfo run id"]
        F["cfo fetch id<br/>report + diff"] --> G["🔍 Review<br/>full checks"] --> H["✅ merge + push"]
    end
    subgraph S["🖥️ Your server — the first officer"]
        C["🤖 Local model + agent CLI<br/>branch agent/id"] --> D{"🚦 Gate"}
        D -- "GATE: PASS" --> E["📄 push + report"]
        D -- "FAIL" --> C
        K["⚙️ Farm<br/>all CPUs"]
    end
    B -- "ssh + git" --> C
    E --> F
    You -. "cfo farm" .-> K
```

## 🚀 Quick start

> First time? The **[user manual](docs/MANUAL.md)** walks you through every step, from what you need before you
> start to your first merged task, including setups other than the reference one.

```sh
# 1. Install on your machine
git clone https://github.com/mandresve/CodeFO.git ~/CodeFO
cd ~/code/my-project                         # any folder, even one without git
~/CodeFO/bin/cfo start                       # guided: where agents run, the crew, the skill, and this project

# 2. Delegate
cp .codefo/tasks/TEMPLATE.md .codefo/tasks/add-search.md   # write the spec, commit it
cfo run add-search                           # the server starts coding; your terminal is free
cfo wait add-search && cfo fetch add-search  # report, gate result, diff summary
cfo merge add-search                         # review, run your full checks, commit, push
```

`cfo start` needs no GPU and no account: it can set up this machine with a free model. It explains each step, asks before
any code goes to a provider, and can be run again to add servers or crew. In another project, `cfo init` is enough:
with no git it offers to set it up, leaving secrets and huge files out.

**What a project needs is installed for you.** `cfo start` and `cfo init` look for it on your machine and on each server: Node goes into CodeFO's own
folder, without root; other programs through the package manager, when it works without a password. `cfo deps` does it again at any time.

### Update

From any version, with one command:

```sh
cd ~/CodeFO && git checkout main && git pull --ff-only && bin/cfo update
```

From 0.11 on, `cfo update` alone does the same.

Your settings, servers, lanes, models and projects stay as they are. Then run `cfo deps` in each project. More in the
[manual](docs/MANUAL.md#35-update-codefo).

### A new project, from an empty folder

```sh
mkdir my-panel && cd my-panel
cfo init          # what do you want to build? a few questions, and it is ready
```

You get a project that already runs, in git, with real tests, a README, a brief with your answers, instructions for your AI captain and for the crew, and the
**first tasks already specified**. The captain adapts them instead of writing them from nothing, and the crew starts at once. In Claude Code, just say what you want
to build: `/codefo` asks what is missing, in your language, and does the rest. There are templates for web apps, sites, APIs, command-line and desktop programs, C, C++, C#,
Rust, firmware for Arduino (Mega and family) and STM32F4, control panels for hardware, control systems, AI, data, research, biomedical signals, OpenBCI and games; make your own from any of them. All the details: **[docs/TEMPLATES.md](docs/TEMPLATES.md)**.

**No server? No GPU?** Everything above works with one laptop: `cfo start --local` sets up a crew there, with a free model if you have no other.

Every project also gets two tools that save the captain's tokens: [Graphify](https://github.com/Graphify-Labs/graphify), a map of the code
to look things up instead of reading files (`cfo map`), and [Ponytail](https://github.com/DietrichGebert/ponytail), which keeps the code
written, by the captain and by the crew, to what the task needs. `--no-tools` leaves them out.

## 📊 Measured, not promised

CodeFO was built and measured while developing a **native-3D strategy game in C++17**: a pure, deterministic
simulation library with unit tests, a game client, data files in two languages, and an ARM64 build for handhelds.
The crew wrote simulation rules, data loaders, save formats and their tests; the captain kept design, UI and art.
Setup: an RTX 4090 with Qwen3.8-27B Q4_K_XL (128k context) through Kilo CLI, and 32 CPUs.

| What | Result |
|---|---|
| Eight tasks in a row (2026-12-16) | **8 of 8 passed the gate on the first run**: 77–331 lines each (code + tests), 5–20 files, **7–43 min, 18 min on average** |
| Model speed | **~50 → 135–153 tokens/s** with speculative decoding (the model's own MTP head + n-grams); the same answers but for near ties |
| Captain's time per task | ~10–15 min to specify and ~10 min to review, while doing other work in parallel |
| Test build, parallel + incremental | **133 s → 53 s** cold, ~30 s warm, on 8 cores (faster on 32) |
| Farm sweep | 144 simulated 30-day games (48 seeds × 3 player profiles) in **10 s** on 30 cores |
| Codex as crew on the captain's machine | End to end in its sandbox: fixed, gated, committed by CodeFO, fetched |
| Quality | Unchanged: every branch is reviewed and fully tested before it merges |

The honest trade-off: delegation is **slower in wall time** than a frontier model writing the code itself, and **far
cheaper in frontier tokens**. It wins when the captain keeps working while the crew codes. The lessons behind
these numbers are in [docs/LESSONS.md](docs/LESSONS.md).

## 👥 Lanes: who is in the crew

A **lane** is one kind of crew member: an agent CLI, a model and how many tasks it takes at once. A project lists
the lanes it accepts (`LANES` in `.codefo/config`); `cfo run` gives each task to the best one that is free.

**Your local model is the first officer.** It is free, private and has no usage limit, so it gets every task up to about 200
lines first. Free cloud models help with small tasks (about 80 lines) while it is busy. Anything bigger is split.

```sh
# The server's model (default lane): Kilo CLI + llama.cpp, one slot per GPU
cfo lane add local --model llama/qwen3.8-27b --servers default

# Codex on this same machine, next to the captain: its cloud model, in its workspace-write sandbox
cfo server add mac local --roles agent            # "local" = this machine; agents only, no farm jobs
cfo lane add codex --agent codex --slots 2 --servers mac

# A model served on this machine by Ollama or LM Studio, driven by Codex
cfo server add mac local --roles agent --managed no --port 11434
cfo lane add qwen-mac --agent codex --oss ollama --model qwen3-coder:30b --servers mac

# Claude Code as crew (print mode), e.g. a smaller model for light tasks
cfo lane add haiku --agent claude --model haiku --servers mac
```

- **Local lanes** (the server's model, `--oss`) have slots on every server they may use; a model CodeFO does not
  start takes tasks only while it answers. **API lanes** (Codex or Claude Code with a cloud model, Gemini…) share
  one pool of slots, and **send the project's code to that provider**: list them in `LANES` only where that is fine.
- **Sandboxes.** Codex runs in its `workspace-write` sandbox with the project folder writable. It keeps `.git`
  read-only, so CodeFO commits and pushes the work when the agent ends (`COMMIT=cfo` in the lane). Claude Code runs
  with edits accepted and shell allowed, without a sandbox.
- `--servers` pins a lane: keep the server's model off your laptop, and Codex where it is logged in.

```sh
# OpenCode with its free DeepSeek model: no account, a daily limit, the code goes to its provider
cfo agent install opencode --on default
cfo lane add deepseek --agent opencode --slots 2 --servers default
```

**The right lane for each task.** A spec says `Size: small`, `medium` or `large`, a lane says the largest it `--takes`,
and each task goes to the local model first, then to the lightest lane that can do it. It also says its `Kind:` (tests, fix, docs…): between equals, the
lane with the best reviews at that kind goes first. CodeFO proposes and the captain decides: `cfo crew <task>` ranks the crew
with its reasons, `Prefer: <lane>` in the spec changes the order, and `cfo rate <task> good|fixed|bad` after each review
teaches the ranking. A lane out of quota hands its task to the next one, and a run
that delivers nothing is tried once more. `Effort: low|medium|high` says how long the model may think. `cfo plan` shows the captain what is free, how each lane has
done, what is ready to run and what would sit idle.

## 🧰 Commands

| | Command | What it does |
|---|---|---|
| **First** | `cfo start` | Guided setup: servers, crew, skill, project; `--yes --local --server --crew` without questions |
| **Machine** | `cfo setup user@host [key]` | Save the server and an SSH key (created if missing) |
| | `cfo doctor` | Check ssh, scripts, agent CLI, CPUs, GPU and model |
| | `cfo server install\|up\|down\|status` | Model scripts on the server; start, stop and inspect the model |
| | `cfo server bench` | Fixed speed check of the model (tokens/s, draft acceptance), to compare settings |
| | `cfo server tunnel [port]` | The model's OpenAI API on your machine, for editors and scripts |
| | `cfo agent install opencode [--on alias]` | OpenCode in CodeFO's own folder, hash checked, no root |
| | `cfo update` | The newest CodeFO from GitHub, and its scripts on your servers |
| | `cfo install-skill` | Link the `/codefo` skill into Claude Code |
| **Servers** | `cfo server add <alias> user@host [--gpus N]` | Register another server (one model instance per GPU) |
| | `cfo servers` | Probe every server at once: CPUs, load, memory, GPUs, model, agents |
| | `cfo setups new <name> --servers 'a b'` · `cfo use <name>` | A project's named setup (committed), and the active one |
| **Project** | `cfo init [name] [--yes]` | Prepare any folder: git if missing, `.codefo/` (config, gate, tasks), `AGENTS.md`, sync |
| | `cfo init --template <name> [--lang …] [--about …] [--set KEY=…] [--github]` | A new project in an empty folder: starter, documents, first tasks. `--github` makes a private repository; public only with `--public` |
| | `cfo deps [--check]` | Install what the project needs (Node and others), here and on its servers; `--check` only says |
| | `cfo templates [show <name> \| copy <name> <new>]` | What a project can start from; copy one to make it yours |
| | `cfo git [--remote URL]` | Who signs the commits, and whether you can push to the remote; says how to fix it |
| | `cfo gate --use make\|cmake\|npm\|cargo\|pytest` | A ready-made gate for that stack (`cfo init` finds it by itself) |
| **Reuse** | `cfo find [--lang L] <words>` · `cfo find --get <owner/repo>` | What already exists on GitHub, with its licence, a line each; a copy to read, outside the project |
| | `cfo skill add <owner/repo> <folder>` | One skill made by others, fixed to a commit, with its licence |
| **Model** | `cfo model [setup\|wait\|test]` | The server's own model: what fits its GPU; llama.cpp built for speed, the model and OpenCode, set up in the background and proved. `cfo init` suggests it |
| | `cfo tools` | Install what saves the captain's tokens and is missing here: Ponytail and Graphify (`cfo init` already does; `--no-tools` leaves them out) |
| | `cfo map outline <file>` · `def\|callers\|tests <name>` · `query "…"` | Look code up in a map instead of reading files; always up to date |
| | `cfo sync` · `cfo gate` | Push `main` to the server · run the gate locally |
| **Plan** | `cfo plan` | Free slots, each lane's record, farm CPUs, the specs ready to run, idle slots |
| **Crew** | `cfo crew [task]` | Who is best for a task and why; without a task, what each lane is good at |
| | `cfo rate <task> good\|fixed\|bad [note]` | Your verdict after the review; the ranking learns from it |
| **Agent** | `cfo run <task> [file] [--on alias]` | Start an agent on the server with a free slot |
| | `cfo queue <task>...` | Start each task as soon as a slot frees up (background) |
| | `cfo queue <task>...` | Start each as slots free; a spec line `Depends on: <id>` holds it until that task is merged (independent tasks run in parallel) |
| | `cfo status [task]` · `cfo wait <task>... [--any]` · `cfo log <task>` | Watch it; `wait` prints each task the moment it ends (`--any`: return at the first, so you can review it while the rest run); full log |
| | `cfo fetch <task>` · `cfo merge <task>` · `cfo stop` | Bring the branch and report, stage the merge, stop the agent |
| **Care** | `cfo tidy [--yes] [--deep] [--list]` | Finished specs in one line each, old builds, what the servers keep, documents that may be old. Shows first; never touches the DNA |
| | `cfo dna [accept]` | What the project is, whatever else changes: `docs/DNA.md`, sealed with your yes |
| | `cfo done <task>` | You did that task without the crew: what waits for it can go on |
| **CPUs** | `cfo farm [--ref R] [--on alias] [--fresh] [--lines N] -- <cmd>` | One command on the least loaded server, in a fresh checkout, with a build cache, its share of the cores and [a summary](docs/FARM.md) |
| | `cfo farm --sweep N [-j J] -- <cmd {i}>` | N runs split over every server's CPUs; failures counted; `cfo farm-get <id>` copies the logs |
| **Lanes** | `cfo lanes` · `cfo lane add <name> [--agent kilo\|codex\|claude\|opencode] [--takes size] [--oss ollama\|lmstudio] …` | The crew: occupancy per lane; add or remove one |
| | `cfo lane agent <name> kilo\|opencode` | Who drives a lane's local model; OpenCode leaves it more context, Kilo is the default of `cfo start` |
| | `cfo secret NAME` | Store an API key on the servers only (stdin, mode 600) |
| **History** | `cfo ledger` · `cfo ledger report [--all] [--since DATE]` | Every task with its duration and size · each model week by week, and the code received for each line of spec |

## 🔌 Works with your setup

The reference setup is what CodeFO is polished on first. Every part of it can be swapped:

| Part | Reference | Also works |
|---|---|---|
| Captain | Claude Code (skill included) | Codex, any agent that runs shell commands, or you |
| Crew | OpenCode or Kilo CLI + the server's model | Codex CLI or Claude Code on the captain's machine; Ollama or LM Studio models; API models (`cfo lane add`) |
| Server OS | Rocky Linux 8 | Any Linux with git, ssh and a POSIX shell; `HOST=local` for a single machine |
| Model server | llama.cpp with speculative decoding, managed by CodeFO | Ollama, vLLM, LM Studio or any OpenAI-compatible server (`--managed no`) |
| Model | Qwen3.8-27B Q4_K_XL, 128k context, ~150 tokens/s | Any coding model that fits your GPU (see the [manual](docs/MANUAL.md#choosing-a-model)) |
| Agent CLI | Kilo CLI | Codex, Claude Code, OpenCode (presets), or any CLI that runs unattended from one prompt (`--cmd`) |
| Tests | Your project's commands | Anything a shell can run; the gate contract is one line: `GATE: PASS` |

## 📚 Documentation

| Read | For |
|---|---|
| [**User manual**](docs/MANUAL.md) | Prerequisites, server setup, the first project, daily use, other setups, troubleshooting |
| [CLAUDE.md](CLAUDE.md) | **AI agents start here**: the captain's loop, what to delegate, the rules |
| [docs/TEMPLATES.md](docs/TEMPLATES.md) | New projects: the templates, languages, your own templates, skills |
| [docs/TASKS.md](docs/TASKS.md) | Writing specs a local model can finish, and the anti-patterns we hit |
| [docs/WORKFLOW.md](docs/WORKFLOW.md) | Roles, the server layout, a task's life, the gate |
| [docs/SERVERS.md](docs/SERVERS.md) | Several servers at once, per-GPU model instances, lanes and the crew on your own machine |
| [docs/FARM.md](docs/FARM.md) | Putting idle CPUs to work: parallel builds, sweeps, fuzzing, benchmarks |
| [docs/SERVER.md](docs/SERVER.md) | The server reference: toolchain, model, agent CLI |
| [docs/LESSONS.md](docs/LESSONS.md) | Dated findings and measurements |

## 🗂️ Repository layout

| Path | Contents |
|---|---|
| `bin/cfo` | The whole CLI: one POSIX shell script (git, ssh, scp and curl are all it needs) |
| `skills/codefo/` | The Claude Code skill (`/codefo`) |
| `templates/` | Per-project config, gate, `AGENTS.md`, task template and the agent's prompt; `projects/` and `parts/` for new projects, `gates/` for each stack |
| `server/` | llama.cpp scripts (`llm/`), the Kilo config example, Rocky 8 setup, `setup/get.sh` (Node, uv) and `setup/sweep.sh` (what runs leave) |
| `docs/` | Manual, guides, lessons, media |
| `tests/test_cfo.sh` | End-to-end test: a throwaway "server" and a fake agent run the full loop, lanes, presets and empty runs (59 checks) |
| `tests/test_start.sh` | First contact: folders without git or in disorder, the guided setup, OpenCode, sizes, plan, lanes out of quota, the crew ranking, effort (90 checks) |
| `tests/test_tools.sh` | Ponytail and Graphify: new and older projects, the map in git and in merges, off, no network (31 checks) |
| `tests/test_multi.sh` | Several fake servers: setups, scheduling, queue, distributed farm, per-GPU instances, unmanaged models (56 checks) |
| `tests/test_model.sh` | `cfo model`: when it is suggested, the setup, the proof, and what goes wrong |
| `tests/test_tidy.sh` | `cfo tidy` and the DNA: what goes, and what never does |
| `tests/test_care.sh` | What a project needs is installed, runs leave nothing behind, the disk, the build cache, the cores, results that are not repeated, the summary, `cfo update` |
| `tests/test_gates.sh` | The ready-made gates and the ledger report |
| `tests/test_templates.sh` | New projects: every template with its own tests, languages, the remote, `cfo find`, skills |

## 🛣️ Roadmap

- [x] Delegated tasks with a gate, reports and a ledger
- [x] CPU farm with sweeps
- [x] Claude Code skill
- [x] A queue: several specs run as slots free up, unattended
- [x] Several GPUs and servers: one agent per slot, farm sweeps over every server
- [x] Lanes: API models, and a crew on the captain's machine (Codex, Claude Code, Ollama, LM Studio)
- [x] Speculative decoding for the managed model, with `cfo server bench`
- [x] Guided setup, projects without git, and a free model to start with
- [x] Tasks placed by size, and `cfo plan`
- [x] Tasks moved to another lane when a provider runs out of quota
- [x] The crew ranked for each task from the captain's reviews (`cfo crew`, `cfo rate`)
- [x] The local model first, free cloud models as help, and the effort set per task
- [ ] Optional farm backends (GNU parallel, Slurm)
- [x] Ledger reports: time and size per task, trends per model
- [x] Ready-made gates for common stacks (Make, CMake, npm, cargo, pytest)
- [x] Project templates, with the first tasks specified, and useful with only one machine
- [ ] One project from several templates (firmware and its panel in one repository)

---

<p align="center">
  <img src="https://img.shields.io/badge/built%20with-Claude%20Code-f0a020?style=flat-square" alt="Built with Claude Code">
  <img src="https://img.shields.io/badge/runs%20on-your%20own%20hardware-1f6feb?style=flat-square" alt="Your hardware">
</p>
<p align="center">
  Made by <b>M.A. Vélez-Guerrero</b> (<a href="https://github.com/mandresve">@mandresve</a>)<br>
  <sub>CodeFO is in early development and is polished first on its author's setup. Issues and ideas from other setups are welcome.</sub>
</p>
