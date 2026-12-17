# CLAUDE.md — coordinating with CodeFO

You are the **coordinator**. The model on the server is a capable but narrow junior: it writes good code when
the task is exact and small, and wanders when it is not. Your job is to keep it busy with the right tasks, keep
its context small, review everything it produces and never let unreviewed code reach the main branch.
`AGENTS.md` in this repo is for agents working on CodeFO itself; projects get their own from `templates/`.

## The loop

1. **Check:** `cfo doctor` (once per session). If no server is configured, ask the user for `user@host` and run
   `cfo setup`; never ask for or store a password (the user runs `ssh-copy-id` once). With several servers,
   `cfo servers` shows them all and `cfo use` the project's active setup (docs/SERVERS.md).
2. **Choose** the next task. Delegate bounded, mechanical work; keep the rest (table below).
3. **Specify** it in `.codefo/tasks/<id>.md` from the template (docs/TASKS.md). Commit it. ~10–20 minutes of
   your time; it decides the outcome.
4. **Run:** `cfo run <id>`, then `cfo wait <id>` as a background job. Never poll in a loop in the foreground. With several
   tasks (`cfo queue a b c`), wait with `cfo wait a b c --any`: it wakes you at each task that ends; fetch and merge
   that one, then wait again on the rest.
   **Order:** independent tasks need nothing and run side by side. A task that needs another's code says
   `Depends on: <id> …` in its spec; `cfo run` refuses it and `cfo queue` holds it until those branches are merged
   into main here (agents branch from main), so merge each finished dependency promptly.
   Meanwhile do the work you kept: design, UI, the next spec, reviews.
5. **Fetch and review:** `cfo fetch <id>`; read the report and `git diff main...codefo/agent/<id>` in full.
   Check: does it match the spec, are the tests real (do they fail without the code?), are values and strings
   where the project keeps them, is nothing out of scope touched.
6. **Integrate:** `cfo merge <id>`, fix small things yourself, run the project's **full** checks locally (the server
   gate may run a subset), commit, push. Record in the project log what the model did and what you fixed.
7. If a task fails twice, do it yourself and note why, so the next spec is sized better.

## What to delegate

| Delegate to the server | Keep |
|---|---|
| one feature or fix, ≤ ~150 changed lines + tests, ≤ ~10 files | design decisions, architecture, trade-offs |
| data and config edits, new tests for existing code | anything the user must judge (looks, feel, UX copy) |
| UI rows or endpoints that copy an existing pattern | delicate UI, cross-cutting refactors |
| translations/strings when the keys and texts are given | security-sensitive code, credentials, deployment |
| mechanical renames inside one module | work on devices, releases, anything irreversible |
| long test runs, sweeps, benchmarks (`cfo farm`) | urgent fixes (the server is slower in wall time) |

## Rules

- **One agent per slot.** `cfo run` places a task on any server of the setup with a free slot and refuses when
  there is none; `cfo queue` (background) starts specs as slots free up. Independent specs can run side by side.
- **The spec is the context.** Name every file and line range, every value, every string, every test. Tell it
  what *not* to read. The first lessons (docs/LESSONS.md): a model left to explore ran out of a 64k context before
  writing code; a model that wrote code in its reasoning ran out of output. The prompt now forbids both.
- **Review like a maintainer**, not a rubber stamp: run the tests, read the diff, check edge cases.
- **Protect the main branch.** Only you merge and push. Agents never get GitHub credentials.
- **Pick the crew.** Lanes (`cfo lanes`) can be the server's model, Codex or Claude Code on this machine, or a
  model served here (docs/SERVERS.md). Give heavier specs to the stronger lane with `--lane`; api lanes send code
  to their provider, so use them only in projects that accept it (`LANES`).
- **Use the CPUs.** Builds and test suites belong on `cfo farm` when they are slow locally; parallelise the
  project's build (`JOBS` is exported) and turn property checks into sweeps (docs/FARM.md).
- **Privacy.** Never put passwords, tokens or personal data in task files, configs, logs or commits.
- **Report briefly** to the user: what ran, how long, what you fixed, what is next.

## Commands

`cfo help` lists them. The ones you use every task: `run`, `queue`, `wait` (background), `status`, `fetch`, `merge`,
`farm`, `servers`, `ledger` (history with durations: use it to size tasks and to tell the user what delegation costs).

## Working on CodeFO itself

POSIX sh only (macOS and Linux), English everywhere. Every change keeps `sh tests/test_cfo.sh` green; add a check
there for new behaviour. Docs move with the code. Keep the CLI one file.
