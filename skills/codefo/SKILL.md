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
2. **A new project, in an empty folder.** Run `cfo templates` (one line each) and choose the closest one yourself. Then ask the user, in ONE message and only what they have not said yet: what it does, who uses it, the first things it must do, what it must respect, the word the template asks for, and whether to create the GitHub repository. Propose your choice of template and the language of the documents, which is by default **the one the user writes to you in**; code, comments and commits are in English unless they say otherwise. Then one command:
   `cfo init --yes --template NAME --lang LANGUAGE --about '…' --set 'USERS=…' --set 'FEATURES=a; b; c' --set 'LIMITS=…' --set ITEM=word [--github]`
   - `--github` makes a **private** repository; `--public` only when the user asked for a public one in so many words.
   - Then read the project's `CLAUDE.md` and follow "The first session". Do not write by hand what the template gave: adapt it.
   - No template fits: `--template other`, and choose the language with the user.
3. **Set up a project that has code.** If it has no git or no `.codefo/config`, propose `cfo init --yes` and run it once the user agrees: it makes the repository, a .gitignore that keeps secrets out, the first commit, and CodeFO's files, finds the main branch, puts the ready-made gate of its stack (Make, CMake, npm, cargo, pytest) and syncs. Then check `TEST` (and `SETUP`/`PROTECTED`) with the user's project commands, fill in the "This project" part of `AGENTS.md`, and commit.
4. **Plan for every resource.** Run `cfo plan`: free slots, each lane's record, ready specs. Split the goal into independent tasks that fill the slots, and give each a `Size:` (small, medium, large), and a `Kind:` (code, tests, fix, refactor, data, ui, docs), and, when useful, `Effort: low|medium|high` (how long the model thinks). The local model gets every task up to ~200 lines first; free cloud models only help with small ones (~80 lines); split anything larger. Placement is automatic; `cfo crew <id>` shows the ranking and why when you doubt it. You decide: accept it, add `Prefer: <lane>` to the spec, or force `--lane`. The sizes and rules are in `<CodeFO>/CLAUDE.md`, "Use every resource".
5. **Write the task.** Use `.codefo/tasks/<id>.md` from `TEMPLATE.md`. Name exact files and line ranges, every value, string and test. Keep it to ~200 changed lines with tests. Commit it.
6. **Run it.** Run `cfo run <id>` (it picks a server with a free slot), then start `cfo wait <id>` as a **background** command. With several specs, `cfo queue a b c` in the background starts each as slots free up, and `cfo wait a b c --any` in the background wakes you as **each** one ends: fetch, review and merge it, then start `cfo wait --any` again on the rest. Tasks that need another task's code get a line `Depends on: <id>` in their spec: `cfo queue` starts the independent ones at once and holds each dependent one until its dependencies are merged into main (so fetch, review and merge them as they end); `cfo run` refuses an unmet one (`--force` overrides). Do the work you kept while you wait.
7. **Review it.** Run `cfo fetch <id>`, read the report and the full diff, then run `cfo merge <id>`. Run the project's full checks, fix, commit and push. Then always `cfo rate <id> good|fixed|bad "why"`: the crew ranking learns from your verdicts.
8. **Use the farm for slow CPU work.** `cfo farm -- '<cmd>'` runs one command; `cfo farm --sweep N -- '<cmd with {i}>'` runs N in parallel, split over every server's CPUs.
9. **Tell the user** briefly what ran, how long (`cfo ledger`), and what you fixed.

## Also

- **Only this machine?** Everything works: `cfo start --local` gives it a crew without a GPU or a server. With no crew at all, `cfo plan` gives the order, and `cfo done <id>` marks each task you did.
- **Screens:** follow the project's `interface` skill (direction once in `docs/DESIGN.md`, one screen by hand, the rest by the crew, one look at the end).
- **Before writing something general:** `cfo find WORDS` (what exists on GitHub, with its licence, a line each). `cfo skill add OWNER/REPO FOLDER` adds one skill of others, fixed to a commit; read it first, and only when it knows something you do not.
- **The server's model:** `cfo init` suggests one when the GPU is like the reference server's. `--yes` sets it up (17.7 GB, about half an hour), so tell the user first, or use `--no-model`. Then `cfo model wait` in the background; write specs meanwhile.
- **The DNA:** `docs/DNA.md` says what the project is and settles doubts. Never change it without the user's yes; then `cfo dna accept`.
- **A program is missing** (Node…), a new machine or a new server: `cfo deps`. **The user wants the newest CodeFO:** `cfo update`, then `cfo deps` in the project.
- **Tidy up** when `cfo plan` says so, or when the user asks: `cfo tidy` shows what it would do, `cfo tidy --yes` does it. Old documents become one task for the crew (`tidy-docs`): read it before you run it, and review its diff for anything true that was lost.
- **How it is going:** `cfo ledger report` (each model week by week, and lines of code received for each line of spec).

## Rules

- Delegate only bounded, mechanical work. Keep design, delicate UI, security, device work and urgent fixes.
- One agent per slot; never two agents on dependent specs at once. Never merge without reviewing and running the full checks yourself.
- Never put secrets or personal data in task files, configs or logs.
