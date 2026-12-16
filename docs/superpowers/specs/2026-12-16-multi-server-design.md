# CodeFO 0.3 — several servers, per-project setups, robustness

Status: draft for approval (2026-12-16)

## Intent

Today `cfo` drives one server (`HOST` in `~/.config/codefo/config`). The user has several machines with GPUs and
CPUs and wants CodeFO to use all of them at once: agents run on whichever server has a free model slot, and the
farm spreads sweeps over every server's CPUs. Which servers and lanes a project uses is a named **setup**, stored
with the project so it persists between sessions. Along the way `cfo` gets sturdier (SSH reuse, retries, input
validation, locking).

## Goals

- Register any number of servers once per machine; `cfo` discovers each one's CPUs, memory, GPUs and model health.
- A project defines one or more setups (`.codefo/setups/<name>.conf`) and remembers the active one (`cfo use`).
- `cfo run` places a task on the best server with a free slot; `wait`, `status`, `log`, `fetch`, `stop`, `merge`
  find the task's server by themselves.
- `cfo farm --sweep N` splits the runs across the setup's servers in proportion to their CPUs and prints one
  summary; a single-command farm runs on the least loaded server.
- `cfo queue TASK...` dispatches tasks as slots free up (a background job), so a full cluster does not mean a refusal.
- Existing single-server installs keep working unchanged.

## Non-goals (this version)

- One model split across several servers (llama.cpp RPC). Each server runs its own model.
- Several model instances on one multi-GPU server (one instance per GPU). Possible follow-up; `SLOTS` per server
  covers the simple case of one large model serving one or more agents.
- A daemon or a persistent queue on a head server (approach 2 below).
- GNU `parallel` / Slurm / Ray integration (approach 3: planned as a later, optional farm backend).

## Anti-goals

- Host names, users or keys in committed files.
- Any server talking to another server, or agents getting credentials. Only this machine opens connections.
- A second file for the CLI, a daemon, or anything that is not POSIX sh.
- Breaking `sh tests/test_cfo.sh` or the single-server flow.

## Approaches

1. **Coordinator schedules from this machine** (chosen). `cfo` probes the servers in parallel over SSH, picks one,
   remembers where each task went. No daemon; servers stay as they are today.
2. Head server with its own queue dispatching to workers. Survives a closed laptop, but needs a daemon and SSH keys
   between servers. Rejected: more moving parts and attack surface.
3. Existing tools (GNU `parallel --sshlogin`, Slurm, Ray). Only solves the CPU half. **Planned later** as an
   optional farm backend (`FARM_BACKEND=parallel`), not in this version.

## Design

### Files

| File | Where | Committed | Holds |
|---|---|---|---|
| `~/.config/codefo/servers/<alias>.conf` | this machine | no | `HOST`, `KEY`, `REMOTE_ROOT`, `LLM_PORT`, `LLM_MANAGED`, `LLM_HEALTH`, `SLOTS`, optional `AGENT_CMD`, `ROLES` |
| `~/.config/codefo/servers/<alias>.facts` | this machine | no | last probe: cpus, mem, gpus, model up, time |
| `~/.config/codefo/lanes/<lane>.conf` | this machine | no | as in 0.2.0; may add `SERVERS='a b'` to restrict a lane |
| `~/.config/codefo/state/<project>/<task>` | this machine | no | `SERVER=alias LANE=lane` of the task's last run |
| `.codefo/setups/<name>.conf` | project | yes | `SERVERS`, `LANES`, `FARM_SERVERS` (aliases only) |
| `.codefo/config` | project | yes | as today, plus `USE=<setup>` (written by `cfo use`) |

Aliases are names (`[A-Za-z0-9_-]`); the setup refers to them, the machine maps them to hosts. A collaborator with
the same project registers their own aliases with the same names.

**Compatibility:** if `servers/` is empty and the machine config has `HOST`, that host is server `default` with the
machine config's settings. If a project has no setup (or `USE` is empty) the implicit setup is
`SERVERS=<every registered server>`, `LANES=$LANES` from `.codefo/config`, `FARM_SERVERS=$SERVERS`.
`CFO_USE=<name>` in the environment overrides `USE` for one command.

### Commands

- `cfo server add ALIAS user@host|local [--key K] [--root DIR] [--port P] [--slots N] [--managed yes|no]` —
  writes the alias file (and the key, as `cfo setup` does today). `cfo setup user@host` stays as a shortcut for
  `server add default`.
- `cfo server rm ALIAS`.
- `cfo servers [--refresh]` — probes every registered server in parallel and prints one row each: alias, host,
  reachable, cpus, load, free memory, GPUs (name, memory used/total, from `nvidia-smi`, else `rocm-smi`, else none),
  model answering, agents running/slots. Writes the `.facts` files. Unreachable servers print `down` and do not
  stop the others.
- `cfo server install|up|down|status|tunnel|untunnel [--on ALIAS]` — as today on one server; `install`, `status`,
  `up`, `down` without `--on` act on every server of the active setup. `tunnel` needs one (the first by default).
- `cfo use [NAME]` — without a name lists the setups and marks the active one; with a name checks it exists and
  sets `USE=NAME` in `.codefo/config` (the user commits it). `cfo setups new NAME` writes a template.
- `cfo init`, `cfo sync` — act on every server of the active setup, in parallel; each server has its own bare repo
  and git remote `codefo-<alias>`. (The old `codefo` remote is left alone; `default` reuses it.)
- `cfo run TASK [file] [--lane L] [--on ALIAS]` — scheduling below.
- `cfo queue TASK... [--lane L] [--poll S]` — runs each task as soon as a slot is free; meant for a background job;
  ends when all have started (then `cfo wait` them).
- `cfo wait|status|log|fetch|stop TASK` — read the task's state file to find its server. `fetch` fetches from
  `codefo-<alias>` into `refs/remotes/codefo/agent/<task>`, so `cfo merge` and the reviewed ref are unchanged.
- `cfo status` with no task: one block per server of the setup (model, slots, running tasks).
- `cfo farm [--ref R] [--on ALIAS] -- CMD` — single command on `--on` or the server with the lowest load/cpus.
- `cfo farm [--ref R] --sweep N [-j J] -- CMD` — distributed sweep (below). `cfo farm-get ID` collects from every
  server that ran part of it.
- `cfo ledger` — gains the server: the lane field becomes `lane@alias`.

### Scheduling `cfo run`

1. Probe the setup's servers in parallel (one SSH call each: reachable, running registry, model health). Down
   servers are skipped with a warning.
2. For each lane of the setup in order: candidate servers are the setup's servers (intersected with the lane's
   `SERVERS` if set) that have the `agent` role. A local lane's slots are per server (`SLOTS` in the server file,
   default 1); an api lane's `SLOTS` are global (a provider rate limit) and counted across all servers.
3. Among candidates with a free slot, prefer a server whose model already answers, then the most free slots, then
   alias order. `--on` forces the server; `--lane` forces the lane.
4. Under a local lock (`mkdir ~/.config/codefo/lock`, stale after 60 s) between choosing and registering, so two
   `cfo run` / `cfo queue` processes cannot take the same slot.
5. Start the model if managed and needed, sync to that server only, launch as today, write the state file and the
   ledger line.

**Roles:** `ROLES` in the server file defaults from the probe: a GPU or `LLM_MANAGED=no` gives `agent farm`;
no GPU gives `farm` only. The user can override (`ROLES=farm` keeps the model server out of agent work).

### Distributed sweep

1. Probe `FARM_SERVERS` (role `farm`, reachable). Weight = cpus (or `-j` per server if given).
2. Push the ref to each server's bare repo (in parallel).
3. Split `0..N-1` into contiguous ranges proportional to the weights (every server with weight > 0 gets ≥ 1 run if
   N allows). The remote script takes `FROM`/`TO` instead of only `SWEEP`; run files keep the global index
   (`run-<i>.log`), so results line up whatever the split.
4. Run all servers' parts in parallel from this machine (background subshells, outputs in a temp dir), wait, then
   print one summary: total runs, failed, wall time, per server `alias: runs, failed, seconds`, and up to five
   failed run ids with their server.
5. A server that fails to start its part is reported; its range is not re-run automatically (v1).

### Robustness (also in this version)

- **SSH reuse:** `ControlMaster=auto`, `ControlPath=~/.config/codefo/cm/%C`, `ControlPersist=120` in `ssh_opts`:
  the many small `rsh` calls stop paying a handshake each.
- **Retry:** `rsh` retries once after 2 s when ssh itself fails (exit 255); `wait` tolerates up to 5 consecutive
  connection failures before giving up, instead of dying on the first.
- **Validation:** task ids are checked in every command that takes one (today only `run` checks; `wait`, `log`,
  `stop`, `fetch`, `status` put the id into a remote shell unchecked). Aliases, setup and lane names, `SLOTS`, `-j`,
  `--sweep` checked to be names or positive integers.
- **Config errors:** a setup naming an unknown alias or lane fails with a message naming the file and the alias.
- **Docs and tests move with the code:** README, MANUAL, FARM, SERVER, CLAUDE.md commands, skill; version 0.3.0.

### Tests (`tests/test_cfo.sh`)

Two fake servers on this machine: aliases `a` and `b`, both `local` with different `REMOTE_ROOT`
(`codefo-a`, `codefo-b`). Checks: setup selection and `cfo use`; init/sync reach both; two tasks run at once land
on different servers when `SLOTS=1`; `wait`/`fetch`/`merge` of a task on `b` work without naming `b`; a third task
is refused by `run` and started by `queue` when a slot frees; a sweep of 10 is split across both and the summary
counts 10; an unknown alias in a setup fails clearly; a bad task id in `log` is refused; the old single-HOST config
still passes the existing checks.

## Left to the builder

Exact output formatting of `cfo servers` and the sweep summary; how probing is parallelised (background subshells
writing temp files is fine); the split rounding rule; internal function names.
