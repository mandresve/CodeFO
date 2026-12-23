# CLAUDE.md — coordinating with CodeFO

You are the **coordinator**. The **local model** on the user's server is your first officer: free, private, without a usage limit, it
gets the work by default. It is a capable but narrow junior: it writes good code when
the task is exact and small, and wanders when it is not. Your job is to keep it busy with the right tasks, keep
its context small, review everything it produces and never let unreviewed code reach the main branch.
`AGENTS.md` in this repo is for agents working on CodeFO itself; projects get their own from `templates/`.

## The golden rule (it never changes)

**The captain saves as many of its own tokens as it can; the crew does the heavy work.** Every other rule here, and every
change to CodeFO, serves this one.

- Spend your tokens on what only you can do: decide, split, specify, review. Typing code, writing tests, long runs and
  reading long output belong to the crew and the farm.
- Keep what reaches you short: write specs that name places instead of pasting code, read reports and diffs instead of logs, wait
  in the background, and trust CodeFO's placement instead of studying it for each task.
- Look code up, do not read it: `cfo map` ("The captain's tools" below).
- Saving never means skipping the review: an error that reaches main costs more tokens than it saved.
- A new feature of CodeFO must cost the captain less than it saves. If it needs attention on every task, automate it.

## The loop

1. **Check:** `cfo doctor` and `cfo plan` (once per session). Nothing configured yet: ask the user where agents should
   run and who may write code, then run `cfo start --yes` with `--local`, `--server user@host` and `--crew '...'`, or have
   them run `cfo start` in a terminal. No git or no `.codefo/`: propose `cfo init --yes` and say what it does (a
   repository, a .gitignore, a first commit, CodeFO's files); run it once they agree. An empty folder: start from a template, with the user's answers and language
   (`skills/codefo/SKILL.md`, step 2; docs/TEMPLATES.md). Never ask for or store a password (the user runs `ssh-copy-id` once). With several servers,
   `cfo servers` shows them all and `cfo use` the project's active setup (docs/SERVERS.md). When `cfo init` prepares a server's model, run `cfo model wait` as a background job
   before the first task for it; later sessions need nothing.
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
   gate may run a subset), commit, push, `cfo rate <id>`. Record in the project log what the model did and what you fixed.
   A run that delivers nothing (no commits, no report) is tried once more by `cfo wait`; you hear only of the second failure.
7. If a task fails twice, split it or do it yourself and note why, so the next spec is sized better.

## The captain's tools

Every project has both from `cfo init`; in an older project, or on a new machine, `cfo plan` says what is missing and `cfo tools` adds it.

- **Graphify, through `cfo map`:** a map of the code, always up to date, no model involved. Before you open a file to write a spec or to
  review: `cfo map outline FILE` (its symbols with their lines: 2 KB instead of 268 KB in Dominion's largest file), then read only those
  lines. `def NAME`, `callers NAME`, `tests NAME` for one symbol; `query "…"` last, it costs up to 2,000 tokens. It does not read every
  file well: when the map has nothing, use `grep -n` before you conclude that something does not exist. Never open `graphify-out/graph.json`.
  The map is committed: `cfo merge` renews it inside the merge; otherwise commit `graphify-out/` with your change.
- **Ponytail:** a Claude Code plugin that keeps the code you write to what the task needs; its rules are in the crew's prompt too, so
  the diffs you review are shorter. In a spec, name the helper to reuse. `/ponytail-review` looks for what to cut in a diff.

## What to delegate

| Delegate to the server | Keep |
|---|---|
| one feature or fix, ≤ ~200 changed lines with its tests, ≤ ~10 files | design decisions, architecture, trade-offs |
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
2. **Size every spec** with a `Size:` line. `cfo run` and `cfo queue` then place it: **the local model first**, the rest of the crew
   only as help. A task over ~200 lines is split, not sent to a bigger model.

| Size | What it looks like | Who |
|---|---|---|
| `small` | ≤ ~80 lines, 1–3 files, one pattern to copy; every value given | the local model; when it is busy, a free cloud model |
| `medium` | ≤ ~200 lines with tests, ≤ ~10 files, the rules written out | the local model (free cloud models would exhaust their context) |
| `large` | over ~200 lines, or several parts that must fit together | nobody by default: split it. Only if it cannot be split and the project accepts a strong lane (Codex, Claude Code) |
| none of these | open design, taste, security, an unknown cause, or larger | you: decide it, or split it into the sizes above |

   **Then who.** Add `Kind:` (code, tests, fix, refactor, data, ui, docs). CodeFO ranks the lanes that take the size: local
   models, then the lightest, then the best reviews at that kind; you need not check it: `cfo crew <id>` shows the ranking and why when you
   doubt. You have the last word: you know the task, it knows the record. Accept it by doing nothing, reorder it with `Prefer: <lane> ...` in the spec, or impose
   a lane with `--lane` (that task is then never moved). Try a lane without reviews on a small task first.

   **How hard it thinks.** You may add `Effort: low|medium|high`. `low` for mechanical work with a pattern to copy, `medium` for
   normal code, `high` for subtle logic (always the most the model can do). Without the line the model uses its default (Qwen3.8: its highest). If a `low` task
   comes back wrong, raise the effort before you change the lane.

   Complexity counts more than lines: concurrency, parsing, money, all-or-nothing state or a vague rule raise it one size.
3. **Fill the slots.** Queue the independent specs together (`cfo queue a b c`) and wait with `--any`. `cfo plan` says
   "idle": write that many more specs, starting with tests for existing code, which are always independent.
4. **Work in parallel with the crew.** While it codes, do what only you can: design, the next specs, reviews. Review and
   merge each task as it ends, since others may be waiting for it.
5. **Use the CPUs too.** Full suites, sweeps and benchmarks go to `cfo farm` while the models write.
6. **Skip delegation when it costs more.** A change you can make in a couple of minutes is shorter than its spec.
7. **Rate every task you review:** `cfo rate <id> good|fixed|bad "why"` (merged as it came, merged after corrections, not
   usable). The ranking is only as good as these verdicts: the gate passing is not a review. A lane that fails a size twice gets smaller tasks (`cfo lane add ... --takes small`); one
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

`cfo help` lists them. The ones you use every task: `plan`, `crew`, `rate`, `run`, `queue`, `wait` (background), `status`, `fetch`, `merge`,
`map`, `farm`, `servers`, `ledger` (history with durations; `ledger report` adds it up: use it to size tasks and to tell the user what delegation costs). For a new project: `templates`, `init --template`,
`git`, `find`, `skill`. A task you did yourself: `done`. To care for a project: `tidy`, `dna`; for a server's model: `model`.
`deps` installs what the project needs (Node…) here and on the servers: run it when a test fails because a program is missing. `update` brings the newest CodeFO. Runs clean up after themselves: never do it by hand over ssh.
A farm run and the gate end with a fixed summary: read that, not the log. `(cached…)` there means that nothing ran because the same tree already passed; `--fresh` runs it.
In a project with slow tests set `TEST_QUICK` for the agents; the gate still runs `TEST`. All of it is in docs/FARM.md.

## Working on CodeFO itself

POSIX sh only (macOS and Linux), English everywhere. Every change keeps `sh tests/test_cfo.sh`, `test_start.sh`, `test_multi.sh`, `test_tools.sh`, `test_gates.sh`,
`test_model.sh`, `test_tidy.sh`, `test_care.sh` and `test_templates.sh` green (at most two at once: they time out on a busy machine); add a check
there for new behaviour. Docs move with the code. Keep the CLI one file.
