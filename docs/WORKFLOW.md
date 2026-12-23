# Workflow

## Roles

- **Coordinator:** Claude Code, Codex or a person on the user's machine. It plans, specifies, reviews, merges,
  pushes and talks to the user.
- **Agent:** the Kilo CLI driving the local model on the server. It works on one task, on one branch, in one
  clone, and passes the gate.
- **Farm:** the server's CPUs. They run commands in throwaway checkouts.

## Server layout (`~/codefo/`)

```
llm/                      start.sh stop.sh restart.sh status.sh build-llama.sh llm.conf logs/ (llm-<k>.log per instance)
running/<project>__<task> "lane pid slot" of each running agent (the slot registry)
node/                     the Node that CodeFO installed, if the server had none
job.sh, cpu/              what runs each build and test, and the share of the cores of each one at work
sweep.sh, tmp/<pid>/      what removes the leftovers of ended runs, and the temporary folder of each run
projects/<name>/
  origin.git              bare repo; the coordinator pushes MAIN here (remote "codefo-<alias>", or "codefo")
  repo/                   the agent's clone; branches agent/<task>
  work/                   task-<id>.md, agent-<id>.log/.start/.end, agent-report-<id>.md
  scratch/<id>/           the task's $WORK: logs of its gate and tests; its build folders go when it ends
  build-cache/            $CFO_BUILD_CACHE, shared by the farm, the gates and the agents; the oldest goes over BUILD_CACHE_GB
  results/                what passed, with RESULT_CACHE: a log each, two weeks
  cache/                  what npm, pip and uv download; deleted when it passes 2 GB
  farm/<run-id>/          run.log or run-<i>.log + run-<i>.code (the checkout is deleted after the run)
```

## A task's life

0. `cfo plan` shows the free slots, each lane's record and the tasks ready to run.
1. `cfo run <id>`:
   - among the project's lanes it keeps those that take the spec's `Size:`, in the order `cfo crew <id>` shows: the spec's `Prefer:`, local
     models, the tightest fit, the best reviews at its `Kind:`, then `LANES` order;
   - it refuses if the task file is missing, if the task is already running, or if no lane has a free slot on any
     server of the setup (`cfo queue` waits instead);
   - it picks a server and a slot ([SERVERS.md](SERVERS.md)), starts the model there if it is stopped, pushes
     MAIN, and copies the task file to `work/`;
   - it creates `agent/<id>` from `origin/MAIN` and launches `AGENT_CMD` with these variables:
     - `CFO_TASK`, `CFO_TASK_FILE`, `CFO_REPORT`, `CFO_GATE`, `WORK`;
     - `CFO_MODEL` (the lane's model), `CFO_EFFORT` (the spec's `Effort:`), `CFO_SLOT`, `CFO_LLM_PORT` and `CFO_LLM_URL` (its model instance);
     - `GIT_AUTHOR_*`/`GIT_COMMITTER_*` set to `AGENT_NAME`/`AGENT_EMAIL` (default `CodeFO`), so the agent's
       commits are by CodeFO whatever git config the server has;
     - `CFO_PROMPT`, made from `templates/agent_prompt.txt`.
   - The project's `SETUP` runs first.
   - With `TEST_QUICK` in `.codefo/config`, the agent is told to check itself with it while it works (`CFO_TEST_QUICK`). The gate always runs the whole `TEST`.
2. The agent reads the context, writes the tests and the code, commits, runs the gate, pushes its branch and
   writes the report.
3. `cfo wait <id>` returns when `work/agent-<id>.end` exists. That file holds the exit code and the end time.
   An agent that ends with exit 0 but pushed no commits and wrote no report has failed: CodeFO records exit 97, and `wait`,
   `status` and the ledger say "nothing delivered". It is tried once more before the
   captain hears of it. A report alone (a diagnosis) or a branch alone counts as a result.
4. `cfo fetch <id>` brings `codefo/agent/<id>`, prints the report, lists any protected paths that were touched,
   and logs the duration and size in the ledger (`~/.config/codefo/ledger.tsv`).
5. `cfo merge <id>` stages a `--no-ff` merge in the working tree. The coordinator then runs the full checks,
   fixes what is needed, commits and pushes to the real remote.
6. `cfo rate <id> good|fixed|bad "why"` records the coordinator's verdict. The next tasks of that kind are placed with it.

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

Each project has its own `origin.git`, clone and work folder on each server. They share the servers' model slots:
the slot registry (`running/`) counts agents of every project. Farm runs can run alongside agents: they use CPUs,
not the GPU.

## Using the model directly

`cfo server tunnel [port]` forwards the model's OpenAI-compatible API to `http://127.0.0.1:<port>/v1` on your
machine. Other tools can use it there: editors, scripts, batch jobs. The model name is `ALIAS` in `llm.conf`.
`cfo server untunnel` closes the tunnel.
