# Several servers and setups

CodeFO can drive any number of servers at once. Agents go to whichever server has a free model slot, and farm sweeps
are split over every server's CPUs. Only your machine opens connections: servers never talk to each other, and no
server holds credentials for another.

## 1. Register the servers (once per machine)

```sh
cfo server add lab1 you@lab1.example.org --gpus 2        # two GPUs: two model instances, two agents at once
cfo server add lab2 you@lab2.example.org                 # one GPU
cfo server add cpu1 you@cpu1.example.org --roles farm    # CPUs only: farm work, never agents
cfo server install --on lab1                             # model scripts on each GPU server (docs/SERVER.md)
cfo servers                                              # probe them all in parallel
```

```
lab1       you@lab1.example.org         up    cpus 32   load 0.41   mem 98 GB gpus 2  model 2/2  agents 0/2  agent+farm
           gpu: NVIDIA GeForce RTX 4090, 1203 MiB, 24564 MiB
           gpu: NVIDIA GeForce RTX 4090, 1190 MiB, 24564 MiB
lab2       you@lab2.example.org         up    cpus 16   load 2.10   mem 40 GB gpus 1  model 1/1  agents 1/1  agent+farm
cpu1       you@cpu1.example.org         up    cpus 64   load 0.02   mem 200 GB gpus 0  model 0/1  agents 0/1  farm
```

Each server is a file in `~/.config/codefo/servers/<alias>.conf`. It holds `HOST`, `KEY`, `REMOTE_ROOT`,
`LLM_PORT`, `LLM_MANAGED`, `INSTANCES`, and optionally `SLOTS`, `ROLES` and `AGENT_CMD`. These files stay on your
machine and are never committed. `cfo server rm <alias>` forgets a server. The server you gave `cfo setup` is still
there as the alias `default`.

| Option | Meaning |
|---|---|
| `--gpus N` | Model instances on that server, one per GPU, on `LLM_PORT`, `LLM_PORT+1`, … Set `GPUS="0 1"` in its `llm.conf` to match. |
| `--slots N` | Agents at once with the local model (default: one per instance). |
| `--roles 'agent farm'` | What the server is for. Default: farm everywhere; agents where a model can run (a GPU, several instances, or `--managed no`). |
| `--managed no` | You run your own model server there (Ollama, vLLM…). |
| `--root DIR` | CodeFO's folder in the server user's home (default `codefo`). |
| `--key K`, `--port P` | Another SSH key, another model port. |

## 2. Describe a setup (once per project)

A setup names the servers (by alias, never by host) and lanes a project uses. Setups live in the project, in
`.codefo/setups/<name>.conf`, and are committed, so the project remembers them.

```sh
cfo setups new lab --servers 'lab1 lab2' --farm 'lab1 lab2 cpu1'
cfo setups new home --servers 'default'
cfo use lab          # writes USE=lab in .codefo/config; commit it
cfo use              # lists the setups, * marks the active one
```

```sh
# .codefo/setups/lab.conf
SERVERS='lab1 lab2'           # where agents may run
FARM_SERVERS='lab1 lab2 cpu1'  # where the farm runs (default: SERVERS)
# LANES='local gemini'        # overrides LANES in .codefo/config
```

`CFO_USE=home cfo run …` uses another setup for one command. A project without a setup uses every registered
server. A collaborator registers their own servers under the same aliases, and the setup works for them too.

`cfo init` and `cfo sync` prepare every server of the setup. Each server has its own bare repo, reached from the
project through the git remote `codefo-<alias>` (`codefo` for `default`).

## 3. Run

- `cfo run <task>` probes the setup's servers in parallel. It picks the first lane of the project with a free slot,
  and on that lane the server whose model already answers and that has the most free slots. `--on <alias>` and
  `--lane <lane>` force the choice. A lock on your machine keeps two `cfo run` from taking the same slot.
- When every slot is busy, `cfo run` refuses. `cfo queue <task>… [--poll S]` (a background job) starts each task
  as soon as a slot frees up.
- CodeFO remembers where each task ran (`~/.config/codefo/state/<project>/<task>`). So `wait`, `status`, `log`,
  `fetch`, `stop` and `merge` need no server name.
- On a multi-GPU server, agent slot *k* talks to model instance *k mod INSTANCES*. It finds the instance's URL in
  `CFO_LLM_URL`; the Kilo example config reads it with `{env:CFO_LLM_URL}`.
- A server that is down is skipped with a warning; the others carry on.
- `cfo status` shows every server of the setup, its model instances, its running tasks and the lanes' occupancy.
- The ledger records each task as `lane@alias`.

## 4. Farm

- `cfo farm --sweep N -- '<cmd {i}>'` splits runs 0..N−1 over `FARM_SERVERS`, in proportion to their CPUs (or
  `-j J` each). It runs every part at once and prints one summary: total runs, failures, and a line per server.
- `cfo farm-get <id>` collects the logs from every server that ran a part.
- A single `cfo farm -- '<cmd>'` runs on the least loaded server, or on `--on <alias>`.

## Lanes across servers

- A **local** lane, the server's own model, has slots on every agent server.
- An **api** lane's `SLOTS` are one pool across all servers, because they stand for the provider's rate limit.
  `cfo lane add … --servers 'lab1'` restricts a lane to some servers.
- A lane's agent: `--agent kilo` (default), `codex`, `claude` or `opencode` write the command for you (`--cmd` for any other
  CLI). Codex and Claude Code use their provider's cloud model, so they are api lanes; `--agent codex --oss
  ollama|lmstudio` drives a model served on that machine instead, a local lane.

### The crew on the captain's machine

The machine you work on can be a server too: `cfo server add mac local --roles agent` (no SSH; tasks run under
`~/codefo/` there; `--roles agent` keeps farm jobs on the real servers). Then pin lanes to it:
- **Codex:** `cfo lane add codex --agent codex --slots 2 --servers mac`. It works in its `workspace-write` sandbox
  with the project folder (`$CFO_PROJECT_DIR`) writable. The sandbox keeps `.git` read-only, so the lane has
  `COMMIT=cfo`: CodeFO commits the agent's changes when it ends, runs the gate itself on that commit, then pushes;
  `cfo fetch` shows that gate under "CodeFO gate (after its commit)". The agent's own gate run allows its
  uncommitted edits (`CFO_COMMIT=cfo`), so it reports the tests, not a false failure.
- **A local model** (Ollama on 11434, LM Studio on 1234): `cfo server add mac local --roles agent --managed no
  --port 11434`, then `cfo lane add qwen-mac --agent codex --oss ollama --model <model> --servers mac`. A model
  CodeFO does not start takes tasks only while it answers. With llama.cpp's scripts installed in `~/codefo/llm`
  (`cfo server install --on mac`), `--managed yes` lets CodeFO start it like on a server.
- **Claude Code:** `cfo lane add haiku --agent claude --model haiku --servers mac` (print mode, edits accepted,
  shell allowed; no sandbox).
- Pin the server's own model with `--servers default`, so a task for it never lands on the laptop.
- **OpenCode with a free model:** `cfo agent install opencode --on lab1`, then `cfo lane add deepseek --agent opencode
  --slots 2 --servers lab1`. It uses DeepSeek V4.1 Flash through OpenCode Zen: no account or key. It is an
  api lane: the code goes to OpenCode and its provider, which state zero retention and no training on it (their
  [terms](https://opencode.ai/v2/docs/console/models/), checked 2026-12-18). It is free "for a limited time", with a daily
  limit that is not published; when it runs out, `cfo wait` moves the task to another lane (below). The free
  models only work inside OpenCode v2. `--auto` runs commands without a sandbox: prefer a server to your own machine.
  `--model provider/model` uses any other model OpenCode has.
- **More free models:** `opencode models` lists them (the ids that end in `-free`). Each can be a lane of its own:
  `cfo lane add muse --agent opencode --model opencode/muse-ember-1.1-free --servers lab1`. Read each model's
  data terms first: some keep the code or train on it. Whether they share one daily limit is not published.
- **Out of quota:** when an api lane's provider refuses for lack of quota, `cfo wait` starts the task again, from main, on
  another lane that takes its size, and waits for it there. The lane gets no new tasks for 60 minutes (`LIMIT_MINUTES` in
  `~/.config/codefo/config`); `cfo lanes` and `cfo plan` show it resting. Only lanes in the project's `LANES` are used, and a
  task run with `--lane` is never moved. The first attempt stays on the server as the branch `attempt/<task>`, with what
  it had not committed.
- **Nothing delivered:** a run that ends with exit 0 but no commits and no report is a failure. `cfo wait` tries it once more,
  on another lane when one is free (with `--lane`, on the same), and tells the captain only if that fails too.
- **Kilo or OpenCode for the local model:** `cfo lane agent local opencode` (or `kilo`) changes who drives it; the model, slots
  and size stay. OpenCode must be on that server (`cfo agent install opencode --on lab1`) and needs no settings there: CodeFO gives it
  the model's address, context and effort on every run, and turns its web tools off. Kilo reads the server's `kilo.jsonc`. The model's
  speed is llama.cpp's either way; OpenCode sends less than half the fixed instructions ([LESSONS.md](LESSONS.md)), so it is
  the one we use.
- **Effort:** a spec's `Effort: low|medium|high` reaches a local model through Kilo or OpenCode (as llama.cpp's `reasoning_effort`; `high`
  becomes the highest level the model's chat template accepts) and Codex and Claude Code as a flag. Lanes of those two made before 0.7.0 need
  `cfo lane add` again. A `--cmd` of your own can use `$CFO_EFFORT`.
- **Sizes:** `--takes small|medium|large` is the largest task a lane is trusted with . By default a
  local model takes `medium` (~200 lines), a free cloud model only `small` (~80), a paid one `large`. `--lane` overrides it.
- `cfo secret NAME` stores a key on every server of the setup (or `--on <alias>`).

## Who is best for a task

CodeFO and the captain decide together. CodeFO knows the record; the captain knows the task.

```
$ cfo crew parser-tests
task parser-tests: small, tests
  local        fit 70   up to medium  0 free of 1  not reviewed yet
  muse         fit 86   up to small   1 free of 1  tests: 2 good, 0 fixed, 0 bad; all: 3 good, 0 fixed, 0 bad
best: local; cfo run would use muse
to change it: a line 'Prefer: LANE' in the task, or cfo run parser-tests --lane LANE
```

1. **Who may:** the lanes in the project's `LANES` whose `--takes` allows the spec's `Size:`.
2. **In what order:** the lanes the spec prefers (`Prefer: a b`); then the local models, which are free, private and
   have no limit; then the tightest fit, so strong lanes stay free; then the best fit for its `Kind:`; then the order of
   `LANES`. A lane with a fit under 40 goes after the others of its group (local or cloud).
3. **Who does it:** the first of them with a free slot that is not out of quota. `--lane` skips all of this.

**The fit** (0–100) comes only from the captain's verdicts, `cfo rate <task> good|fixed|bad`, on every project of this
machine: 1, ½ and 0 points. A review of another kind counts a quarter. Every lane starts at 70 as if it had two earlier
reviews, so a new lane gets its chance and one result does not decide. A second verdict on a task replaces the first.
Passing the gate earns nothing by itself: three free models passed it on every trial task, and two of them hid mistakes.
