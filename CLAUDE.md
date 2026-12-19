# CLAUDE.md — coordinating with CodeFO

You are the **coordinator**. The model on the server is a capable but narrow junior: it writes good code when
the task is exact and small, and wanders when it is not. Your job is to keep it busy with the right tasks, keep
its context small, review everything it produces and never let unreviewed code reach the main branch.
`AGENTS.md` in this repo is for agents working on CodeFO itself; projects get their own from `templates/`.

## The loop

1. **Check:** `cfo doctor` and `cfo plan` (once per session). Nothing configured yet: ask the user where agents should
   run and who may write code, then run `cfo start --yes` with `--local`, `--server user@host` and `--crew '...'`, or have
   them run `cfo start` in a terminal. No git or no `.codefo/`: propose `cfo init --yes` and say what it does (a
   repository, a .gitignore, a first commit, CodeFO's files); run it once they agree. Never ask for or store a password (the user runs `ssh-copy-id` once). With several servers,
   `cfo servers` shows them all and `cfo use` the project's active setup (docs/SERVERS.md).
2. **Choose** the next tasks, plural: split the work so that independent parts fill every free slot ("Use every
   resource" below). Delegate bounded, mechanical work; keep the rest (table).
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

## Use every resource

An idle slot is wasted, and so is a strong model on a trivial task. Before each round of work run `cfo plan`: it shows the
free slots, each lane's record, the farm's CPUs, the specs that are ready and the slots with nothing to run.

1. **Split first.** Break the goal into tasks with few dependencies: data and rules first, then what uses them. Add
   `Depends on:` only where one needs another's code; two tasks that edit the same lines also depend on each other.
2. **Size every spec** with a `Size:` line. `cfo run` and `cfo queue` then place it on the lightest lane that takes it.

| Size | What it looks like | Who |
|---|---|---|
| `small` | ≤ ~80 lines, 1–3 files, one pattern to copy; every value given | any lane; the lightest is chosen |
| `medium` | ≤ ~300 lines with tests, ≤ ~10 files, the rules written out | the server's model, OpenCode's free model |
| `large` | several parts that must fit together, or subtle state, still fully specified | strong lanes only (Codex, Claude Code) |
| none of these | open design, taste, security, an unknown cause, or larger | you: decide it, or split it into the sizes above |

   Complexity counts more than lines: concurrency, parsing, money, all-or-nothing state or a vague rule raise it one size.
3. **Fill the slots.** Queue the independent specs together (`cfo queue a b c`) and wait with `--any`. `cfo plan` says
   "idle": write that many more specs, starting with tests for existing code, which are always independent.
4. **Work in parallel with the crew.** While it codes, do what only you can: design, the next specs, reviews. Review and
   merge each task as it ends, since others may be waiting for it.
5. **Use the CPUs too.** Full suites, sweeps and benchmarks go to `cfo farm` while the models write.
6. **Skip delegation when it costs more.** A change you can make in a couple of minutes is shorter than its spec.
7. **Learn from the record.** A lane that fails a size twice gets smaller tasks (`cfo lane add ... --takes small`); one
   that never fails can be trusted with more. A provider's limit ran out: `cfo wait` moves the task to
   another lane of `LANES` by itself, unless you chose the lane with `--lane`.
8. **Privacy first.** Placement never overrides it: only lanes in the project's `LANES` get its code.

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

`cfo help` lists them. The ones you use every task: `plan`, `run`, `queue`, `wait` (background), `status`, `fetch`, `merge`,
`farm`, `servers`, `ledger` (history with durations: use it to size tasks and to tell the user what delegation costs).

## Working on CodeFO itself

POSIX sh only (macOS and Linux), English everywhere. Every change keeps `sh tests/test_cfo.sh` and `sh tests/test_start.sh` green; add a check
there for new behaviour. Docs move with the code. Keep the CLI one file.
