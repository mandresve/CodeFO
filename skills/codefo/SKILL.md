---
name: codefo
description: Delegate coding and testing to the user's remote server through CodeFO (cfo) — a local model writes code for small, fully specified tasks on agent/<id> branches, and the server's CPUs run builds, tests and parallel sweeps — to save Claude tokens. Use when the user says "CodeFO", "cfo", "delegate to the server", "use the local model", "use the server's CPUs", or invokes /codefo; also when a project has a .codefo/ folder and the user asks to keep delegating.
---

# CodeFO — coordinate the server's local model and CPUs

CodeFO lives in the folder this skill links to (`readlink ~/.claude/skills/codefo` → `<CodeFO>/skills/codefo`;
the CLI is `<CodeFO>/bin/cfo`). Read `<CodeFO>/CLAUDE.md` before the first delegation of a session. It is the
coordinator's guide: the loop, what to delegate, and the rules. Read `docs/TASKS.md` before writing your first task spec.

**Golden rule, never to be changed:** the captain saves as many of its own tokens as it can, and the crew does the heavy work. Decide, specify and review; delegate the rest.

**Look code up, do not read it.** In a CodeFO project, before opening a source file: `cfo map outline FILE`, then read only the lines you need; `cfo map def|callers|tests NAME` for one symbol; `cfo map query "…"` last (up to 2,000 tokens). When the map has nothing, `grep -n` before concluding that something does not exist. Never open `graphify-out/graph.json` (one line of many MB). If `cfo map` or `cfo plan` says a tool is missing, run `cfo tools` (Graphify and the Ponytail plugin, on by default in every project). Commit `graphify-out/` with your changes.

## Quick path

1. **Check the server.** Run `cfo doctor`.
   - Nothing configured: ask where agents should run (this machine, a server as `user@host`, or both) and which crew the user accepts (a cloud model receives the code). Then run `cfo start --yes --local --server user@host --crew 'opencode codex'` with what they chose, or have them run `cfo start` in a terminal, which asks everything. A new server needs `ssh-copy-id` once, run by the user.
   - Never ask for or store a password.
   - Several servers: `cfo servers` probes them all; `cfo use` shows the project's active setup (`docs/SERVERS.md`).
2. **Set up the project.** If it has no git or no `.codefo/config`, propose `cfo init --yes` and run it once the user agrees: it makes the repository, a .gitignore that keeps secrets out, the first commit, and CodeFO's files, finds the main branch and the test command, and syncs. Then check `TEST` (and `SETUP`/`PROTECTED`) with the user's project commands, fill in the "This project" part of `AGENTS.md`, and commit.
3. **Plan for every resource.** Run `cfo plan`: free slots, each lane's record, ready specs. Split the goal into independent tasks that fill the slots, and give each a `Size:` (small, medium, large), and a `Kind:` (code, tests, fix, refactor, data, ui, docs), and, when useful, `Effort: low|medium|high` (how long the model thinks). The local model gets every task up to ~200 lines first; free cloud models only help with small ones (~80 lines); split anything larger. Placement is automatic; `cfo crew <id>` shows the ranking and why when you doubt it. You decide: accept it, add `Prefer: <lane>` to the spec, or force `--lane`. The sizes and rules are in `<CodeFO>/CLAUDE.md`, "Use every resource".
4. **Write the task.** Use `.codefo/tasks/<id>.md` from `TEMPLATE.md`. Name exact files and line ranges, every value, string and test. Keep it to ~200 changed lines with tests. Commit it.
5. **Run it.** Run `cfo run <id>` (it picks a server with a free slot), then start `cfo wait <id>` as a **background** command. With several specs, `cfo queue a b c` in the background starts each as slots free up, and `cfo wait a b c --any` in the background wakes you as **each** one ends: fetch, review and merge it, then start `cfo wait --any` again on the rest. Tasks that need another task's code get a line `Depends on: <id>` in their spec: `cfo queue` starts the independent ones at once and holds each dependent one until its dependencies are merged into main (so fetch, review and merge them as they end); `cfo run` refuses an unmet one (`--force` overrides). Do the work you kept while you wait.
6. **Review it.** Run `cfo fetch <id>`, read the report and the full diff, then run `cfo merge <id>`. Run the project's full checks, fix, commit and push. Then always `cfo rate <id> good|fixed|bad "why"`: the crew ranking learns from your verdicts.
7. **Use the farm for slow CPU work.** `cfo farm -- '<cmd>'` runs one command; `cfo farm --sweep N -- '<cmd with {i}>'` runs N in parallel, split over every server's CPUs.
8. **Tell the user** briefly what ran, how long (`cfo ledger`), and what you fixed.

## Rules

- Delegate only bounded, mechanical work. Keep design, delicate UI, security, device work and urgent fixes.
- One agent per slot; never two agents on dependent specs at once. Never merge without reviewing and running the full checks yourself.
- Never put secrets or personal data in task files, configs or logs.
