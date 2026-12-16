# CodeFO — Code First Officer

CodeFO lets a coordinating agent (Claude Code, Codex, or a person) **delegate coding and testing to a remote server**:
- a **local model** on the server's GPU writes code for small, fully specified tasks;
- the server's **CPUs** run builds, test suites and parallel sweeps.

The coordinator spends its tokens on design, task specs, review and integration. The server does the typing and
the waiting. It works with any git project.

```
 your machine (coordinator)                         server (GPU + many CPUs)
 ─────────────────────────                          ───────────────────────────────────────────
 project repo ── cfo sync ───────────────────────▶  ~/codefo/projects/<name>/origin.git (bare)
 .codefo/tasks/<id>.md ── cfo run <id> ───────────▶  repo/ (agent clone) on branch agent/<id>
                                                     Kilo CLI ⇄ llama-server (local model, :8080)
                                                     gate → push agent/<id> → report
 cfo fetch <id> ◀── branch + report ──────────────   work/agent-report-<id>.md
 review, full checks, merge, push to GitHub
 cfo farm -- <cmd>  ─────────────────────────────▶  farm/<run>/ fresh checkout, all cores
```

## What it measured on its first project

Dominion was the first project, on 2026-12-15/16. Setup: RTX 4090, Qwen3.8-27B Q4_K_XL, about 50 tokens/s, a 128k context, 32 CPUs.
- **Speed:** a task of about 300 lines (code plus tests) took the model about 35 minutes. The coordinator spent another 15–25 minutes writing the spec and reviewing. That is slower in wall time than the coordinator writing it, but it costs far fewer coordinator tokens.
- **Quality:** it is unchanged, because every branch passes the coordinator's review and the project's full checks before it merges.
- **CPUs:** a native test build that compiled each file in parallel went from 133 s to 53 s on 8 cores. On 32 cores it is faster still.

Details: [docs/LESSONS.md](docs/LESSONS.md).

## Install

On your machine (macOS or Linux):
```sh
git clone https://github.com/mandresve/CodeFO.git ~/CodeFO      # or wherever you keep it
ln -s ~/CodeFO/bin/cfo /usr/local/bin/cfo                         # or add bin/ to PATH
cfo setup user@server                                             # writes ~/.config/codefo/config, makes a key
ssh-copy-id -i ~/.ssh/id_ed25519_codefo.pub user@server           # once; the password is never stored
cfo server install && cfo doctor
cfo install-skill                                                 # the /codefo skill for Claude Code
```
On the server, follow [docs/SERVER.md](docs/SERVER.md) once: toolchain, the model, llama.cpp and the Kilo CLI.

## Use it in a project

```sh
cd my-project
cfo init                       # .codefo/config, .codefo/gate.sh, AGENTS.md, .codefo/tasks/TEMPLATE.md
$EDITOR .codefo/config         # TEST (how to run the tests on the server), SETUP, PROTECTED
git add .codefo AGENTS.md && git commit -m "Add CodeFO"
cp .codefo/tasks/TEMPLATE.md .codefo/tasks/add-x.md && $EDITOR .codefo/tasks/add-x.md
git add .codefo/tasks/add-x.md && git commit -m "Task add-x"
cfo run add-x                  # pushes main to the server and starts the agent; returns at once
cfo wait add-x                 # (in the background) returns when it ends
cfo fetch add-x                # the branch, the report, any protected paths touched
git diff main...codefo/agent/add-x
cfo merge add-x                # merge into the working tree; run the full checks; commit; push
cfo farm -- 'make -j"$JOBS" test'               # any command on the server's CPUs
cfo farm --sweep 200 -- './sim --seed {i}'      # 200 runs in parallel, failures counted
```

## Files

| Path | What |
|---|---|
| `bin/cfo` | the CLI (POSIX sh; needs git, ssh, scp, curl) |
| `CLAUDE.md` | **start here if you are an agent**: how to coordinate with CodeFO |
| `skills/codefo/SKILL.md` | the Claude Code skill (`cfo install-skill`) |
| `templates/` | per-project config, gate, AGENTS.md, task template, the agent's prompt |
| `server/` | model scripts (`llm/`), Kilo config example, Rocky 8 setup |
| `docs/` | [WORKFLOW](docs/WORKFLOW.md) · [TASKS](docs/TASKS.md) · [FARM](docs/FARM.md) · [SERVER](docs/SERVER.md) · [LESSONS](docs/LESSONS.md) |
| `tests/test_cfo.sh` | end-to-end test with `HOST=local` and a fake agent |

## Safety

- The model listens on the server's localhost only. To use it from your machine, run `cfo server tunnel`.
- The agent works on `agent/<task>` branches in a server-side bare repo. It has no GitHub access. Only the coordinator pushes to GitHub.
- The gate refuses changes to protected paths. The coordinator reviews every diff before merging.
- No password is stored anywhere; the server is reached with an SSH key.
