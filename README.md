<p align="center">
  <img src="docs/media/banner.svg" alt="CodeFO — Code First Officer" width="820">
</p>

<h3 align="center">Your AI captain plans. A local model writes the code. Idle CPUs run the tests.</h3>

<p align="center">
  <img src="https://img.shields.io/badge/POSIX-sh-1f6feb?style=flat-square" alt="POSIX sh">
  <img src="https://img.shields.io/badge/macOS%20%C2%B7%20Linux-supported-2ea043?style=flat-square" alt="macOS and Linux">
  <img src="https://img.shields.io/badge/local%20LLM-llama.cpp%20%C2%B7%20any%20OpenAI%20API-b06bff?style=flat-square" alt="Local LLM">
  <img src="https://img.shields.io/badge/Claude%20Code-skill%20included-f0a020?style=flat-square" alt="Claude Code skill">
  <img src="https://img.shields.io/badge/tests-16%20passing-2ea043?style=flat-square" alt="Tests">
  <img src="https://img.shields.io/badge/version-0.1.0-555?style=flat-square" alt="Version">
</p>

<p align="center">
  <a href="docs/MANUAL.md"><b>User manual</b></a> ·
  <a href="#-quick-start"><b>Quick start</b></a> ·
  <a href="CLAUDE.md">For AI agents</a> ·
  <a href="docs/TASKS.md">Writing tasks</a> ·
  <a href="docs/FARM.md">The CPU farm</a> ·
  <a href="docs/LESSONS.md">Lessons</a>
</p>

---

**CodeFO** (*Code First Officer*) turns a spare GPU box into a second pair of hands for your AI coding agent.

The agent on your machine (Claude Code, Codex, or you) is the **captain**. It designs, writes precise task specs,
reviews and merges. CodeFO hands each task to a **local model on your server**, which writes the code and the
tests on its own branch. The work must pass a gate before the captain sees it. Meanwhile the server's **idle
CPUs** run your builds, test suites and sweeps of hundreds of seeds.

> **Why?** Frontier-model tokens are your scarcest resource. Typing boilerplate, wiring data, adding tests and
> waiting for builds don't need them. Spend them on judgement, and let your own hardware do the rest.

<table>
<tr>
<td width="33%" valign="top">

### 🧠 Delegate code
`cfo run <task>` sends a written spec to a local model, such as Qwen 27B on an RTX 4090. It codes on
`agent/<task>`, runs the tests, passes the gate, pushes the branch and writes a report.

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
git clone https://github.com/mandresve/CodeFO.git && cd CodeFO
ln -s "$PWD/bin/cfo" ~/.local/bin/cfo        # any folder on your PATH
cfo setup you@your-server                    # makes an SSH key + ~/.config/codefo/config
ssh-copy-id -i ~/.ssh/id_ed25519_codefo.pub you@your-server   # once (the password is never stored)
cfo server install && cfo doctor             # model scripts on the server, then a health check
cfo install-skill                            # optional: the /codefo skill for Claude Code

# 2. Use it in any git project
cd ~/code/my-project
cfo init                                     # .codefo/config + gate + AGENTS.md + task template
cp .codefo/tasks/TEMPLATE.md .codefo/tasks/add-search.md   # write the spec, commit it
cfo run add-search                           # the server starts coding; your terminal is free
cfo wait add-search && cfo fetch add-search  # report, gate result, diff summary
cfo merge add-search                         # review, run your full checks, commit, push
```

## 📊 Measured, not promised

The first project to use it was [Dominion](https://github.com/mandresve), a native-3D strategy game in C++17. The
setup was an RTX 4090, Qwen3.8-27B Q4 at about 50 tokens/s with a 128k context, and 32 CPUs.

| What | Result |
|---|---|
| A 300-line feature (code + tests) | **~35 min** by the local model, first try, gate passed. Review: one indentation fix |
| Captain's time per task | ~15 min to specify and ~10–15 min to review, while doing other work in parallel |
| Native test build, parallel + incremental | **133 s → 53 s** cold, ~30 s warm, on 8 cores (faster on 32) |
| Farm sweep | 64 parallel jobs in 2 s |
| Quality | Unchanged: every branch is reviewed and fully tested before it merges |

The honest trade-off: delegation is **slower in wall time** than a frontier model writing the code itself, and **far
cheaper in frontier tokens**. It wins when the captain keeps working while the officer codes. The lessons behind
these numbers are in [docs/LESSONS.md](docs/LESSONS.md).

## 🧰 Commands

| | Command | What it does |
|---|---|---|
| **Machine** | `cfo setup user@host [key]` | Save the server and an SSH key (created if missing) |
| | `cfo doctor` | Check ssh, scripts, agent CLI, CPUs, GPU and model |
| | `cfo server install\|up\|down\|status` | Model scripts on the server; start, stop and inspect the model |
| | `cfo server bench` | Fixed speed check of the model (tokens/s, draft acceptance), to compare settings |
| | `cfo server tunnel [port]` | The model's OpenAI API on your machine, for editors and scripts |
| | `cfo install-skill` | Link the `/codefo` skill into Claude Code |
| **Servers** | `cfo server add <alias> user@host [--gpus N]` | Register another server (one model instance per GPU) |
| | `cfo servers` | Probe every server at once: CPUs, load, memory, GPUs, model, agents |
| | `cfo setups new <name> --servers 'a b'` · `cfo use <name>` | A project's named setup (committed), and the active one |
| **Project** | `cfo init [name]` | Add `.codefo/` (config, gate, tasks) and an `AGENTS.md` |
| | `cfo sync` · `cfo gate` | Push `main` to the server · run the gate locally |
| **Agent** | `cfo run <task> [file] [--on alias]` | Start an agent on the server with a free slot |
| | `cfo queue <task>...` | Start each task as soon as a slot frees up (background) |
| | `cfo status [task]` · `cfo wait <task>` · `cfo log <task>` | Watch it, block until it ends (run in the background), full log |
| | `cfo fetch <task>` · `cfo merge <task>` · `cfo stop` | Bring the branch and report, stage the merge, stop the agent |
| **CPUs** | `cfo farm [--ref R] [--on alias] -- <cmd>` | One command on all cores of the least loaded server, in a fresh checkout |
| | `cfo farm --sweep N [-j J] -- <cmd {i}>` | N runs split over every server's CPUs; failures counted; `cfo farm-get <id>` copies the logs |
| **History** | `cfo ledger` | Every task with its duration and size |

## 🔌 Works with your setup

The reference setup is what CodeFO is polished on first. Every part of it can be swapped:

| Part | Reference | Also works |
|---|---|---|
| Captain | Claude Code (skill included) | Codex, any agent that runs shell commands, or you |
| Server OS | Rocky Linux 8 | Any Linux with git, ssh and a POSIX shell; `HOST=local` for a single machine |
| Model server | llama.cpp, managed by CodeFO | Ollama, vLLM, LM Studio or any OpenAI-compatible server (`LLM_MANAGED=no`) |
| Model | Qwen3.8-27B Q4_K_XL, 128k context | Any coding model that fits your GPU (see the [manual](docs/MANUAL.md#choosing-a-model)) |
| Agent CLI | Kilo CLI | Any CLI that runs unattended from one prompt (`AGENT_CMD`) |
| Tests | Your project's commands | Anything a shell can run; the gate contract is one line: `GATE: PASS` |

## 📚 Documentation

| Read | For |
|---|---|
| [**User manual**](docs/MANUAL.md) | Prerequisites, server setup, the first project, daily use, other setups, troubleshooting |
| [CLAUDE.md](CLAUDE.md) | **AI agents start here**: the captain's loop, what to delegate, the rules |
| [docs/TASKS.md](docs/TASKS.md) | Writing specs a local model can finish, and the anti-patterns we hit |
| [docs/WORKFLOW.md](docs/WORKFLOW.md) | Roles, the server layout, a task's life, the gate |
| [docs/SERVERS.md](docs/SERVERS.md) | Several servers at once, per-GPU model instances, per-project setups |
| [docs/FARM.md](docs/FARM.md) | Putting idle CPUs to work: parallel builds, sweeps, fuzzing, benchmarks |
| [docs/SERVER.md](docs/SERVER.md) | The server reference: toolchain, model, agent CLI |
| [docs/LESSONS.md](docs/LESSONS.md) | Dated findings and measurements |

## 🗂️ Repository layout

| Path | Contents |
|---|---|
| `bin/cfo` | The whole CLI: one POSIX shell script (git, ssh, scp and curl are all it needs) |
| `skills/codefo/` | The Claude Code skill (`/codefo`) |
| `templates/` | Per-project config, gate, `AGENTS.md`, task template and the agent's prompt |
| `server/` | llama.cpp scripts (`llm/`), the Kilo config example, Rocky 8 setup |
| `docs/` | Manual, guides, lessons, media |
| `tests/test_cfo.sh` | End-to-end test: a throwaway "server" and a fake agent run the full loop |
| `tests/test_multi.sh` | Several fake servers: setups, scheduling, queue, distributed farm, per-GPU instances |

## 🛣️ Roadmap

- [x] Delegated tasks with a gate, reports and a ledger
- [x] CPU farm with sweeps
- [x] Claude Code skill
- [x] A queue: several specs run as slots free up, unattended
- [x] Several GPUs and servers: one agent per slot, farm sweeps over every server
- [ ] Optional farm backends (GNU parallel, Slurm)
- [ ] Ledger reports: time and size per task, success rate per model
- [ ] Ready-made gates for common stacks (Make, CMake, npm, cargo, pytest)

---

<p align="center">
  <img src="https://img.shields.io/badge/built%20with-Claude%20Code-f0a020?style=flat-square" alt="Built with Claude Code">
  <img src="https://img.shields.io/badge/runs%20on-your%20own%20hardware-1f6feb?style=flat-square" alt="Your hardware">
</p>
<p align="center">
  Made by <b>M.A. Vélez-Guerrero</b> (<a href="https://github.com/mandresve">@mandresve</a>)<br>
  <sub>CodeFO is in early development and is polished first on its author's setup. Issues and ideas from other setups are welcome.</sub>
</p>
