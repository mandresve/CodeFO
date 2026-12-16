# Several servers, setups, robustness — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `cfo` schedules agents and farm sweeps across several servers, using each server's GPUs and CPUs, with a
per-project setup file that persists.

**Architecture:** Still one POSIX sh file. A server alias is loaded into the existing globals (`HOST`, `KEY`,
`REMOTE_ROOT`, `LLM_PORT`, …) by `use_server ALIAS`; every existing `rsh`/`rcp` call then targets that server.
Parallel work runs each server in a subshell `( use_server a; … ) > tmp &` and waits.

**Tech Stack:** POSIX sh, ssh/scp, git, llama.cpp `llama-server`.

**Spec:** `docs/superpowers/specs/2026-12-16-multi-server-design.md` (plus: user asked for one model instance per GPU).

## Global Constraints

- POSIX sh only (macOS and Linux); the CLI stays one file (`bin/cfo`); English everywhere.
- `sh tests/test_cfo.sh` stays green after every task; the 0.2.0 checks are not edited except where output moved.
- No host, user or key in any committed file; aliases only in `.codefo/`.
- Names: aliases, setups, lanes `[A-Za-z0-9_-]+`; task ids `[A-Za-z0-9._-]+`; counts positive integers.
- Version 0.3.0.

## Review Focus

- A server that is down or slow during `run`/`servers`/`farm`: skipped with a warning, others proceed.
- Two `cfo run`/`queue` processes at once: the lock keeps them from taking the same slot.
- A task id with shell metacharacters given to `log`/`wait`/`stop`/`fetch`/`status`: refused before any ssh.
- A project with the old single `HOST` and no setup: behaves exactly as 0.2.0.
- A sweep where N < number of servers: no server gets an empty or negative range; total runs = N.

---

### Task 1: Robustness core

**Files:** Modify `bin/cfo` (transport, validation, lock); Test `tests/test_cfo.sh`.

**Produces:** `valid_id KIND VALUE` (dies unless it matches; KIND task|name|int), `with_lock CMD...`,
`ssh_opts` with ControlMaster (`ControlPath=$CONF_DIR/cm/%C`, `ControlPersist=120`), `rsh` retrying once on 255.

- [ ] Tests: `log 'x;touch pwned'` fails and creates no `pwned`; same for `wait`, `stop`, `fetch`, `status`.
- [ ] Implement; `wait` tolerates 5 consecutive connection failures.

### Task 2: Server registry and probing

**Produces:** `server_names` (registry or `default` from machine `HOST`), `use_server ALIAS` (resets to machine
defaults, sources `servers/ALIAS.conf`, sets `S_SLOTS`, `S_ROLES`, `S_INSTANCES`), `probe_servers ALIAS...` →
lines `alias<TAB>up|down<TAB>cpus<TAB>load<TAB>memfree<TAB>gpus<TAB>model<TAB>busy` in parallel, cached as
`.facts`. Commands `server add|rm`, `servers [--refresh]`, `--on` for `server install|up|down|status|tunnel`.

- [ ] Tests: `server add a local --root codefo-a --slots 1`, same for `b`; `servers` lists both `up`; a third alias
  pointing at an unreachable host prints `down` and the command still exits 0 with a and b listed.

### Task 3: Setups

**Produces:** `load_setup` (sets `SETUP_NAME`, `SERVERS`, `LANES`, `FARM_SERVERS`; implicit setup when none),
commands `use [NAME]`, `setups new NAME`; `init` and `sync` act on every server of the setup in parallel with
remotes `codefo-<alias>` (`default` keeps `codefo`).

- [ ] Tests: `setups new duo` + `SERVERS='a b'`; `use duo` writes `USE=duo`; `use` marks it; init creates both bare
  repos; a setup naming `zzz` fails with a message naming `zzz`.

### Task 4: Scheduling, queue, task routing

**Produces:** `pick_slot LANE_FILTER ON` → `alias lane`; state file `$CONF_DIR/state/<project>/<task>`
(`SERVER=… LANE=…`); `task_server TASK` (uses state, falls back to the only server); remote registry line
`lane pid slot`; env `CFO_SLOT`, `CFO_LLM_PORT`, `CFO_LLM_URL` given to the agent; `queue TASK... [--poll S]`;
`wait|status|log|fetch|stop` route by state; ledger lane field `lane@alias`.

- [ ] Tests: with duo, two sleeping tasks land on a and b; a third is refused by `run`; `queue` starts it after one
  ends; `fetch`/`merge` of the task on b work without naming b; `--on b` forces b.

### Task 5: Distributed farm

**Produces:** remote farm script with `FROM`/`TO`; `split_ranges N weights...`; `farm --sweep` over `FARM_SERVERS`
in parallel with one summary (`sweep: N runs, F failed, S s` kept as the first line, then per-server lines);
single-command farm on `--on` or least `load/cpus`; `farm-get ID` from every server that has it.

- [ ] Tests: duo sweep of 10 with one failing index → `sweep: 10 runs, 1 failed`, both servers have run files;
  sweep of 1 over two servers works; `farm-get` collects 10 logs.

### Task 6: One model instance per GPU

**Files:** `server/llm/{start,stop,status}.sh`, `llm.conf.example`, `server/kilo/kilo.jsonc.example`, `bin/cfo`.

**Produces:** `llm.conf` `GPUS` (device ids, e.g. `"0 1"`; empty = one instance as today); instance k listens on
`PORT+k` with `CUDA_VISIBLE_DEVICES`/`HIP_VISIBLE_DEVICES` set to its GPU, pid `logs/llm-k.pid`, log
`logs/llm-k.log`. Server file `INSTANCES` (default 1; `server add --gpus N`); slot k uses port
`LLM_PORT + k % INSTANCES`; default `SLOTS = INSTANCES`. Kilo example reads `{env:CFO_LLM_URL}`.

- [ ] Tests: server `c` with `--gpus 2 --slots 2`: two tasks get `CFO_LLM_PORT` 8080 and 8081 (the fake agent
  writes it into its report).

### Task 7: Docs and release

README, MANUAL, FARM, SERVER, WORKFLOW, CLAUDE.md commands, `skills/codefo/SKILL.md`, `cfo help`, VERSION 0.3.0.
