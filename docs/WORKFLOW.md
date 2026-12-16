# Workflow

## Roles

- **Coordinator:** Claude Code, Codex or a person on the user's machine. It plans, specifies, reviews, merges,
  pushes and talks to the user.
- **Agent:** the Kilo CLI driving the local model on the server. It works on one task, on one branch, in one
  clone, and passes the gate.
- **Farm:** the server's CPUs. They run commands in throwaway checkouts.

## Server layout (`~/codefo/`)

```
llm/                      start.sh stop.sh restart.sh status.sh build-llama.sh llm.conf logs/
projects/<name>/
  origin.git              bare repo; the coordinator pushes MAIN here (remote "codefo" in the project)
  repo/                   the agent's clone; branches agent/<task>
  work/                   task-<id>.md, agent-<id>.log/.start/.end, agent-report-<id>.md, gate logs ($WORK)
  farm/<run-id>/          run.log or run-<i>.log + run-<i>.code (the checkout is deleted after the run)
```

## A task's life

1. `cfo run <id>`:
   - it refuses if another agent is running (one GPU slot) or if the task file is missing;
   - it starts the model if it is stopped, pushes MAIN, and copies the task file to `work/`;
   - it creates `agent/<id>` from `origin/MAIN` and launches `AGENT_CMD` with these variables:
     - `CFO_TASK`, `CFO_TASK_FILE`, `CFO_REPORT`, `CFO_GATE`, `WORK`;
     - `CFO_PROMPT`, made from `templates/agent_prompt.txt`.
   - The project's `SETUP` runs first.
2. The agent reads the context, writes the tests and the code, commits, runs the gate, pushes its branch and
   writes the report.
3. `cfo wait <id>` returns when `work/agent-<id>.end` exists. That file holds the exit code and the end time.
4. `cfo fetch <id>` brings `codefo/agent/<id>`, prints the report, lists any protected paths that were touched,
   and logs the duration and size in the ledger (`~/.config/codefo/ledger.tsv`).
5. `cfo merge <id>` stages a `--no-ff` merge in the working tree. The coordinator then runs the full checks,
   fixes what is needed, commits and pushes to the real remote.

## Gate

`.codefo/gate.sh` (from the template) checks four things:
- it is on an `agent/*` branch;
- it has a common base with `origin/MAIN`;
- no `PROTECTED` path changed and nothing is uncommitted;
- `TEST` passes.

It ends with `GATE: PASS` or `GATE: FAIL`. A project can replace the script; the contract is only that last
line and the exit code. The server gate may run a subset of the checks (for example, no cross-arch builds). The
coordinator always runs the full set before merging.

## Several projects

Each project has its own `origin.git`, clone and work folder. They all share one model, so only one agent runs at
a time across projects. Farm runs can run alongside an agent: they use CPUs, not the GPU.

## Using the model directly

`cfo server tunnel [port]` forwards the model's OpenAI-compatible API to `http://127.0.0.1:<port>/v1` on your
machine. Other tools can use it there: editors, scripts, batch jobs. The model name is `ALIAS` in `llm.conf`.
`cfo server untunnel` closes the tunnel.
