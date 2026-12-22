# Graph Report - CodeFO  (2026-12-22)

## Corpus Check
- 139 files · ~76,294 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 19 file(s) not represented in the graph (top: .conf 7, (none) 3, .axaml 3)

## Summary
- 738 nodes · 1375 edges · 110 communities (33 shown, 77 thin omitted)
- Extraction: 98% EXTRACTED · 2% INFERRED · 0% AMBIGUOUS · INFERRED: 22 edges (avg confidence: 0.91)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `b836969c`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- package.json
- cli.py
- README.md
- test_gates.sh
- MANUAL.md
- CodeFO 0.3 — several servers, per-project setups, robustness
- compilerOptions
- test_start.sh
- WindowTests.cs
- CLAUDE.md — coordinating with CodeFO
- test_templates.sh
- main.cpp
- Review Focus
- test_tools.sh
- test_multi.sh
- Several servers and setups
- test_cfo.sh
- App.csproj
- Setting up a CodeFO server
- Writing tasks the local model can finish
- Workflow
- main.rs
- restart.sh script
- cli.rs
- run
- AGENTS.md — for unattended coding agents (CodeFO)
- @NAME@: the brief
- FARM.md
- LESSONS.md
- TASKS.md
- CodeFO — coordinate the server's local model and CPUs
- CLAUDE.md: @NAME@
- .codefo/gate.sh
- build-llama.sh
- opencode.sh
- templates/gate.sh
- pytest.sh
- AGENTS.md
- TEMPLATE.md
- tpl-ai.md
- create_app
- tpl-cpp.md
- tpl-data.md
- tpl-firmware.md
- tpl-game.md
- tpl-hmi.md
- tpl-research.md
- tpl-signals.md
- tpl-site.md
- How @NAME@ looks and behaves
- 2026-12-20-captain-tools-design.md
- status.sh
- rocky8.sh
- cargo.sh
- cmake.sh
- make.sh
- npm.sh
- language.md
- notebooks/SKILL.md
- notebook.sh
- pycheck/files/check.sh
- PROTOCOL.md
- cli/files/README.md
- cli/tasks/base-settings.md
- cli/tasks/base-store.md
- cpp/files/check.sh
- cpp/files/README.md
- base-config.md
- base-random.md
- base-state.md
- other/files/README.md
- rust/files/check.sh
- rust/files/README.md
- rust/tasks/base-commands.md
- rust/tasks/base-settings.md
- rust/tasks/base-store.md
- web/files/check.sh
- web/files/README.md
- base-saved.md
- base-screen.md
- web/tasks/base-store.md
- task.md
- @SLUG@
- Info.cs
- tpl-c.md
- tpl-control.md
- tpl-openbci.md
- interface/SKILL.md
- api/files/README.md
- api/tasks/base-store.md
- csharp/files/check.sh
- csharp/files/README.md
- csharp/tasks/base-screen.md
- csharp/tasks/base-settings.md
- csharp/tasks/base-store.md

## God Nodes (most connected - your core abstractions)
1. `compilerOptions` - 13 edges
2. `CLAUDE.md — coordinating with CodeFO` - 9 edges
3. `create_app()` - 8 edges
4. `Review Focus` - 8 edges
5. `CodeFO 0.3 — several servers, per-project setups, robustness` - 8 edges
6. `run()` - 7 edges
7. `7. Other setups` - 7 edges
8. `Setting up a CodeFO server` - 7 edges
9. `Several servers and setups` - 7 edges
10. `Writing tasks the local model can finish` - 7 edges

## Surprising Connections (you probably didn't know these)
- `Task `tpl-api`: a project template for web APIs` --references--> `test_unknown_path_is_404()`  [INFERRED]
  .codefo/tasks/tpl-api.md → templates/projects/api/files/tests/test_health.py
- `Task `tpl-api`: a project template for web APIs` --references--> `test_importing_creates_no_file()`  [INFERRED]
  .codefo/tasks/tpl-api.md → templates/projects/api/files/tests/test_health.py
- `Task `tpl-api`: a project template for web APIs` --references--> `create_app()`  [INFERRED]
  .codefo/tasks/tpl-api.md → templates/projects/api/files/app/main.py
- `Task `tpl-api`: a project template for web APIs` --references--> `client()`  [INFERRED]
  .codefo/tasks/tpl-api.md → templates/projects/api/files/tests/conftest.py
- `Task `tpl-api`: a project template for web APIs` --references--> `test_health()`  [INFERRED]
  .codefo/tasks/tpl-api.md → templates/projects/api/files/tests/test_health.py

## Import Cycles
- None detected.

## Communities (110 total, 77 thin omitted)

### Community 2 - "package.json"
Cohesion: 0.07
Nodes (34): jsdom, react, react-dom, @testing-library/dom, @testing-library/react, @types/react, @types/react-dom, typescript (+26 more)

### Community 3 - "cli.py"
Cohesion: 0.21
Nodes (5): build_parser(), cmd_info(), main(), UserError, Task `base-commands`: add, list and remove from the command line

### Community 4 - "README.md"
Cohesion: 0.15
Nodes (12): 🧰 Commands, 🧠 Delegate code, 📚 Documentation, ✨ How it works, 👥 Lanes: who is in the crew, 📊 Measured, not promised, 🚀 Quick start, 🗂️ Repository layout (+4 more)

### Community 5 - "test_gates.sh"
Cohesion: 0.14
Nodes (15): CFO_INTERACTIVE, CFO_SYSTEM_BIN, CFO_TOOLS, check(), CODEFO_CONFIG_DIR, fake(), GIT_CONFIG_NOSYSTEM, HOME (+7 more)

### Community 6 - "MANUAL.md"
Cohesion: 0.06
Nodes (31): 1. What you need before you start, 2.1 Toolchain, 2.2 GPU driver and CUDA, 2.3 Choosing a model, 2.4 llama.cpp, 2.5 The agent CLI, 2. Prepare the server, 3.1 Get CodeFO (+23 more)

### Community 7 - "CodeFO 0.3 — several servers, per-project setups, robustness"
Cohesion: 0.13
Nodes (14): Anti-goals, Approaches, CodeFO 0.3 — several servers, per-project setups, robustness, Commands, Design, Distributed sweep, Files, Goals (+6 more)

### Community 8 - "compilerOptions"
Cohesion: 0.13
Nodes (14): compilerOptions, jsx, lib, module, moduleResolution, noEmit, noUncheckedIndexedAccess, noUnusedLocals (+6 more)

### Community 9 - "test_start.sh"
Cohesion: 0.16
Nodes (11): CFO_INTERACTIVE, CFO_NPM_REGISTRY, CFO_SYSTEM_BIN, CFO_TOOLS, check(), CODEFO_CONFIG_DIR, GIT_CONFIG_NOSYSTEM, HOME (+3 more)

### Community 10 - "WindowTests.cs"
Cohesion: 0.07
Nodes (9): Tests, App, Application, MainViewModel, Title, MainWindow, Program, TestApp (+1 more)

### Community 11 - "CLAUDE.md — coordinating with CodeFO"
Cohesion: 0.22
Nodes (9): CLAUDE.md — coordinating with CodeFO, Commands, Rules, The captain's tools, The golden rule (it never changes), The loop, Use every resource, What to delegate (+1 more)

### Community 12 - "test_templates.sh"
Cohesion: 0.19
Nodes (11): CFO_INTERACTIVE, CFO_SYSTEM_BIN, CFO_TOOLS, check(), CODEFO_CONFIG_DIR, fake_ssh(), GIT_CONFIG_NOSYSTEM, HOME (+3 more)

### Community 13 - "main.cpp"
Cohesion: 0.26
Nodes (5): version(), main(), check_result(), failures(), main()

### Community 14 - "Review Focus"
Cohesion: 0.18
Nodes (10): Global Constraints, Review Focus, Several servers, setups, robustness — Implementation Plan, Task 1: Robustness core, Task 2: Server registry and probing, Task 3: Setups, Task 4: Scheduling, queue, task routing, Task 5: Distributed farm (+2 more)

### Community 15 - "test_tools.sh"
Cohesion: 0.24
Nodes (10): CFO_INTERACTIVE, CFO_SYSTEM_BIN, check(), CODEFO_CONFIG_DIR, GIT_CONFIG_NOSYSTEM, HOME, new(), PATH (+2 more)

### Community 16 - "test_multi.sh"
Cohesion: 0.22
Nodes (9): CFO_CONNECT_TIMEOUT, CFO_TOOLS, CFO_USE, check(), CODEFO_CONFIG_DIR, FAKE_SLEEP, GIT_CONFIG_NOSYSTEM, HOME (+1 more)

### Community 17 - "Several servers and setups"
Cohesion: 0.25
Nodes (8): 1. Register the servers (once per machine), 2. Describe a setup (once per project), 3. Run, 4. Farm, Lanes across servers, Several servers and setups, The crew on the captain's machine, Who is best for a task

### Community 18 - "test_cfo.sh"
Cohesion: 0.29
Nodes (7): CFO_TOOLS, check(), CODEFO_CONFIG_DIR, FAKE_SLEEP, GIT_CONFIG_NOSYSTEM, HOME, test_cfo.sh script

### Community 19 - "App.csproj"
Cohesion: 0.14
Nodes (11): Avalonia (12.2.2), Avalonia.Desktop (12.2.2), Avalonia.Headless.XUnit (12.2.2), Avalonia.Themes.Fluent (12.2.2), CommunityToolkit.Mvvm (8.4.2), Microsoft.NET.Test.Sdk (18.13.0), xunit.runner.visualstudio (3.1.5), xunit.v3 (3.2.2) (+3 more)

### Community 20 - "Setting up a CodeFO server"
Cohesion: 0.29
Nodes (7): 1. Access from your machine, 2. Toolchain (on the server), 3. The model, 4. The agent CLI, 5. Check, Maintenance, Setting up a CodeFO server

### Community 21 - "Writing tasks the local model can finish"
Cohesion: 0.29
Nodes (7): Anti-patterns (each one seen), Effort, Example, Kind, and who does it, Size, What a good spec contains, Writing tasks the local model can finish

### Community 22 - "Workflow"
Cohesion: 0.29
Nodes (7): A task's life, Gate, Roles, Server layout (`~/codefo/`), Several projects, Using the model directly, Workflow

### Community 23 - "main.rs"
Cohesion: 0.43
Nodes (5): Failure, Usage, main(), run(), USAGE

### Community 24 - "restart.sh script"
Cohesion: 0.33
Nodes (4): restart.sh script, health(), start.sh script, stop.sh script

### Community 25 - "cli.rs"
Cohesion: 0.53
Nodes (3): info_shows_the_version(), run(), wrong_arguments_show_the_usage_and_exit_with_2()

### Community 27 - "AGENTS.md — for unattended coding agents (CodeFO)"
Cohesion: 0.40
Nodes (4): AGENTS.md — for unattended coding agents (CodeFO), Hard limits, How to work, This project

### Community 28 - "@NAME@: the brief"
Cohesion: 0.40
Nodes (4): Decisions, First things it must do, @NAME@: the brief, Open questions

### Community 29 - "FARM.md"
Cohesion: 0.50
Nodes (3): Good uses, Not for the farm, The farm: using the server's CPUs

### Community 30 - "LESSONS.md"
Cohesion: 0.29
Nodes (3): 2026-12-20: a map of the code for the captain, First project: a C++17 game (2026-12-15/16), Lessons and measurements

### Community 31 - "TASKS.md"
Cohesion: 0.33
Nodes (3): Project templates, The remote repository, Your own templates

### Community 32 - "CodeFO — coordinate the server's local model and CPUs"
Cohesion: 0.50
Nodes (3): CodeFO — coordinate the server's local model and CPUs, Quick path, Rules

### Community 33 - "CLAUDE.md: @NAME@"
Cohesion: 0.50
Nodes (3): CLAUDE.md: @NAME@, Rules, The first session (delete this section when it is done)

### Community 42 - "create_app"
Cohesion: 0.06
Nodes (10): Task `tpl-api`: a project template for web APIs, Task `tpl-webhmi`: a project template for control panels for hardware in the browser, test_notebooks_are_committed_without_outputs(), create_app(), client(), test_health(), test_importing_creates_no_file(), test_unknown_path_is_404() (+2 more)

### Community 51 - "How @NAME@ looks and behaves"
Cohesion: 0.50
Nodes (3): Every screen, Hardware and measures, when there are, How @NAME@ looks and behaves

## Knowledge Gaps
- **57 isolated node(s):** `PATH`, `Avalonia (12.2.2)`, `Avalonia.Desktop (12.2.2)`, `Avalonia.Themes.Fluent (12.2.2)`, `CommunityToolkit.Mvvm (8.4.2)` (+52 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 371 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **77 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `CLAUDE.md — coordinating with CodeFO` connect `CLAUDE.md — coordinating with CodeFO` to `TASKS.md`?**
  _High betweenness centrality (0.003) - this node is a cross-community bridge._
- **What connects `PATH`, `Avalonia (12.2.2)`, `Avalonia.Desktop (12.2.2)` to the rest of the system?**
  _57 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `cfo` be split into smaller, more focused modules?**
  _Cohesion score 0.0635465865178188 - nodes in this community are weakly interconnected._
- **Why does `Several servers and setups` connect `Several servers and setups` to `LESSONS.md`?**
  _High betweenness centrality (0.002) - this node is a cross-community bridge._
- **Should `run_task` be split into smaller, more focused modules?**
  _Cohesion score 0.14564564564564564 - nodes in this community are weakly interconnected._
- **Should `package.json` be split into smaller, more focused modules?**
  _Cohesion score 0.07179487179487179 - nodes in this community are weakly interconnected._
- **Should `test_gates.sh` be split into smaller, more focused modules?**
  _Cohesion score 0.1437908496732026 - nodes in this community are weakly interconnected._