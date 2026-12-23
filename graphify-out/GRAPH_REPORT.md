# Graph Report - CodeFO  (2026-12-22)

## Corpus Check
- 314 files · ~122,339 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 34 file(s) not represented in the graph (top: .conf 20, (none) 3, .axaml 3)

## Summary
- 1476 nodes · 2532 edges · 235 communities (62 shown, 173 thin omitted)
- Extraction: 98% EXTRACTED · 2% INFERRED · 0% AMBIGUOUS · INFERRED: 59 edges (avg confidence: 0.9)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `ce452d3c`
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
- Input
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
- setup.sh
- cli.rs
- Page
- AGENTS.md — for unattended coding agents (CodeFO)
- @NAME@: the brief
- test_model.sh
- argparse
- TASKS.md
- CodeFO — coordinate the server's local model and CPUs
- CLAUDE.md: @NAME@
- .codefo/gate.sh
- test_health.py
- opencode.sh
- templates/gate.sh
- pytest.sh
- AGENTS.md
- TEMPLATE.md
- Session
- pytest
- pathlib
- test_checksum.cpp
- MainWindow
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
- webhmi/files/tests/test_main.py
- test_care.sh
- numpy
- interface/SKILL.md
- api/files/README.md
- api/tasks/base-store.md
- csharp/files/check.sh
- csharp/files/README.md
- csharp/tasks/base-screen.md
- csharp/tasks/base-settings.md
- csharp/tasks/base-store.md
- test_tidy.sh
- json
- 7. Other setups
- 2. Prepare the server
- dataclasses
- simulate
- CodeFO: its DNA
- @NAME@: its DNA
- raw/README.md
- data/files/README.md
- base-clean.md
- base-summary.md
- tidy-docs.md
- MostFrequent
- hmi/files/tests/test_simulated.py
- webhmi/files/tests/test_simulated.py
- webhmi/files/app/main.py
- example
- typing
- Dataset
- openbci/files/tests/test_recording.py
- signals/files/tests/test_recording.py
- get.sh
- The boards
- sweep.sh
- The design
- public/main.js
- ai/files/tests/test_main.py
- The farm: using the server's CPUs
- 1. What you need before you start
- The model
- The control
- tpl-c.md
- tpl-control.md
- tpl-cpp.md
- tpl-hmi.md
- tpl-research.md
- tpl-signals.md
- tpl-site.md
- ai/files/data/raw/README.md
- ai/files/README.md
- base-metrics.md
- base-errors.md
- base-routes.md
- c/files/check.sh
- c/files/README.md
- c/tasks/base-filter.md
- base-parse.md
- base-ring.md
- control/files/data/raw/README.md
- control/files/README.md
- base-adaptive.md
- base-compare.md
- base-fuzzy.md
- base-pid.md
- firmware/files/check.sh
- firmware/files/README.md
- base-control.md
- firmware/tasks/base-protocol.md
- game/files/check.sh
- play.sh
- game/files/README.md
- game/tasks/base-random.md
- base-replay.md
- base-session.md
- hmi/files/README.md
- hmi/tasks/base-link.md
- hmi/tasks/base-panel.md
- hmi/tasks/base-protocol.md
- hmi/tasks/base-recorder.md
- openbci/files/data/raw/README.md
- MONTAGE.md
- openbci/files/docs/STUDY.md
- openbci/files/README.md
- openbci/tasks/base-filter.md
- base-packages.md
- base-quality.md
- base-record.md
- openbci/tasks/base-windows.md
- research/files/data/raw/README.md
- research/files/docs/STUDY.md
- research/files/README.md
- base-analysis.md
- research/tasks/base-report.md
- base-sweep.md
- signals/files/data/raw/README.md
- signals/files/docs/STUDY.md
- signals/files/README.md
- base-detect.md
- base-validate.md
- signals/tasks/base-windows.md
- site/files/README.md
- base-catalog.md
- base-contact.md
- base-publish.md
- webhmi/files/README.md
- webhmi/tasks/base-link.md
- base-live.md
- webhmi/tasks/base-panel.md
- webhmi/tasks/base-protocol.md
- webhmi/tasks/base-recorder.md

## God Nodes (most connected - your core abstractions)
1. `FirstOrder` - 17 edges
2. `Session` - 16 edges
3. `run()` - 13 edges
4. `compilerOptions` - 13 edges
5. `Proportional` - 12 edges
6. `MostFrequent` - 11 edges
7. `Page` - 11 edges
8. `example()` - 10 edges
9. `run()` - 10 edges
10. `Input` - 10 edges

## Surprising Connections (you probably didn't know these)
- `Task `tpl-ai`: a project template for machine learning` --references--> `MostFrequent`  [INFERRED]
  .codefo/tasks/done/tpl-ai.md → templates/projects/ai/files/app/baseline.py
- `Task `tpl-api`: a project template for web APIs` --references--> `client()`  [INFERRED]
  .codefo/tasks/done/tpl-api.md → templates/projects/api/files/tests/conftest.py
- `Task `tpl-data`: a project template for data analysis` --references--> `DataError`  [INFERRED]
  .codefo/tasks/done/tpl-data.md → templates/projects/data/files/app/load.py
- `Task `tpl-game`: a project template for video games, serious games included` --references--> `Session`  [INFERRED]
  .codefo/tasks/done/tpl-game.md → templates/projects/openbci/files/app/session.py
- `Task `tpl-ai`: a project template for machine learning` --references--> `Dataset`  [INFERRED]
  .codefo/tasks/done/tpl-ai.md → templates/projects/ai/files/app/data.py

## Import Cycles
- None detected.

## Communities (235 total, 173 thin omitted)

### Community 2 - "package.json"
Cohesion: 0.07
Nodes (34): jsdom, react, react-dom, @testing-library/dom, @testing-library/react, @types/react, @types/react-dom, typescript (+26 more)

### Community 3 - "cli.py"
Cohesion: 0.20
Nodes (5): build_parser(), cmd_info(), main(), UserError, Task `base-commands`: add, list and remove from the command line

### Community 4 - "README.md"
Cohesion: 0.10
Nodes (17): 2026-12-20: a map of the code for the captain, First project: a C++17 game (2026-12-15/16), Lessons and measurements, A new project, from an empty folder, 🧰 Commands, 🧠 Delegate code, 📚 Documentation, ✨ How it works (+9 more)

### Community 5 - "test_gates.sh"
Cohesion: 0.13
Nodes (17): CFO_INTERACTIVE, CFO_NO_DEPS, CFO_NO_MODEL, CFO_SYSTEM_BIN, CFO_TOOLS, check(), CODEFO_CONFIG_DIR, fake() (+9 more)

### Community 6 - "MANUAL.md"
Cohesion: 0.12
Nodes (15): 3.1 Get CodeFO, 3.2 Connect to the server, 3.3 Install the model scripts and check, 3.4 Claude Code (optional), 3.5 Update CodeFO, 3. Install on your machine, 4.1 Ponytail and Graphify, 4. Your first project (+7 more)

### Community 7 - "CodeFO 0.3 — several servers, per-project setups, robustness"
Cohesion: 0.13
Nodes (14): Anti-goals, Approaches, CodeFO 0.3 — several servers, per-project setups, robustness, Commands, Design, Distributed sweep, Files, Goals (+6 more)

### Community 8 - "compilerOptions"
Cohesion: 0.13
Nodes (14): compilerOptions, jsx, lib, module, moduleResolution, noEmit, noUncheckedIndexedAccess, noUnusedLocals (+6 more)

### Community 9 - "test_start.sh"
Cohesion: 0.14
Nodes (13): CFO_INTERACTIVE, CFO_NO_DEPS, CFO_NO_MODEL, CFO_NPM_REGISTRY, CFO_SYSTEM_BIN, CFO_TOOLS, check(), CODEFO_CONFIG_DIR (+5 more)

### Community 10 - "WindowTests.cs"
Cohesion: 0.07
Nodes (9): Tests, App, Application, MainViewModel, Title, MainWindow, Program, TestApp (+1 more)

### Community 11 - "CLAUDE.md — coordinating with CodeFO"
Cohesion: 0.22
Nodes (9): CLAUDE.md — coordinating with CodeFO, Commands, Rules, The captain's tools, The golden rule (it never changes), The loop, Use every resource, What to delegate (+1 more)

### Community 12 - "test_templates.sh"
Cohesion: 0.16
Nodes (13): CFO_INTERACTIVE, CFO_NO_DEPS, CFO_NO_MODEL, CFO_SYSTEM_BIN, CFO_TOOLS, check(), CODEFO_CONFIG_DIR, fake_ssh() (+5 more)

### Community 13 - "Input"
Cohesion: 0.07
Nodes (29): Task `tpl-game`: a project template for video games, serious games included, version(), main(), check_result(), failures(), main(), Input, down (+21 more)

### Community 14 - "Review Focus"
Cohesion: 0.18
Nodes (10): Global Constraints, Review Focus, Several servers, setups, robustness — Implementation Plan, Task 1: Robustness core, Task 2: Server registry and probing, Task 3: Setups, Task 4: Scheduling, queue, task routing, Task 5: Distributed farm (+2 more)

### Community 15 - "test_tools.sh"
Cohesion: 0.19
Nodes (12): CFO_INTERACTIVE, CFO_NO_DEPS, CFO_NO_MODEL, CFO_SYSTEM_BIN, check(), CODEFO_CONFIG_DIR, GIT_CONFIG_NOSYSTEM, HOME (+4 more)

### Community 16 - "test_multi.sh"
Cohesion: 0.18
Nodes (11): CFO_CONNECT_TIMEOUT, CFO_NO_DEPS, CFO_NO_MODEL, CFO_TOOLS, CFO_USE, check(), CODEFO_CONFIG_DIR, FAKE_SLEEP (+3 more)

### Community 17 - "Several servers and setups"
Cohesion: 0.25
Nodes (8): 1. Register the servers (once per machine), 2. Describe a setup (once per project), 3. Run, 4. Farm, Lanes across servers, Several servers and setups, The crew on the captain's machine, Who is best for a task

### Community 18 - "test_cfo.sh"
Cohesion: 0.22
Nodes (9): CFO_NO_DEPS, CFO_NO_MODEL, CFO_TOOLS, check(), CODEFO_CONFIG_DIR, FAKE_SLEEP, GIT_CONFIG_NOSYSTEM, HOME (+1 more)

### Community 19 - "App.csproj"
Cohesion: 0.14
Nodes (11): Avalonia (12.2.2), Avalonia.Desktop (12.2.2), Avalonia.Headless.XUnit (12.2.2), Avalonia.Themes.Fluent (12.2.2), CommunityToolkit.Mvvm (8.4.2), Microsoft.NET.Test.Sdk (18.13.0), xunit.runner.visualstudio (3.1.5), xunit.v3 (3.2.2) (+3 more)

### Community 20 - "Setting up a CodeFO server"
Cohesion: 0.25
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

### Community 24 - "setup.sh"
Cohesion: 0.14
Nodes (26): PATH, build-llama.sh script, restart.sh script, ask(), check(), compiler(), fail(), find_model() (+18 more)

### Community 25 - "cli.rs"
Cohesion: 0.53
Nodes (3): info_shows_the_version(), run(), wrong_arguments_show_the_usage_and_exit_with_2()

### Community 26 - "Page"
Cohesion: 0.08
Nodes (8): CliTest, run(), run(), test_counts_the_csv_files(), test_missing_folder_is_one_line_and_exits_with_1(), Page, pages(), SiteTest

### Community 27 - "AGENTS.md — for unattended coding agents (CodeFO)"
Cohesion: 0.40
Nodes (4): AGENTS.md — for unattended coding agents (CodeFO), Hard limits, How to work, This project

### Community 28 - "@NAME@: the brief"
Cohesion: 0.40
Nodes (4): Decisions, First things it must do, @NAME@: the brief, Open questions

### Community 29 - "test_model.sh"
Cohesion: 0.14
Nodes (17): CFO_INTERACTIVE, CFO_NO_DEPS, CFO_NPM_REGISTRY, CFO_SYSTEM_BIN, CFO_TICK, CFO_TOOLS, check(), CODEFO_CONFIG_DIR (+9 more)

### Community 30 - "argparse"
Cohesion: 0.27
Nodes (4): build_parser(), main(), build_parser(), main()

### Community 31 - "TASKS.md"
Cohesion: 0.33
Nodes (5): Project templates, Screens, and skills made by others, The languages, The remote repository, Your own templates

### Community 32 - "CodeFO — coordinate the server's local model and CPUs"
Cohesion: 0.40
Nodes (4): Also, CodeFO — coordinate the server's local model and CPUs, Quick path, Rules

### Community 33 - "CLAUDE.md: @NAME@"
Cohesion: 0.50
Nodes (3): CLAUDE.md: @NAME@, Rules, The first session (delete this section when it is done)

### Community 35 - "test_health.py"
Cohesion: 0.20
Nodes (3): Task `tpl-api`: a project template for web APIs, test_importing_creates_no_file(), test_unknown_path_is_404()

### Community 37 - "templates/gate.sh"
Cohesion: 0.83
Nodes (3): run_test(), say(), gate.sh script

### Community 41 - "Session"
Cohesion: 0.05
Nodes (14): Task `tpl-openbci`: a project template for OpenBCI boards, SimulatedBoard, describe(), Layout, main(), BoardError, Session, test_a_board_that_does_not_exist() (+6 more)

### Community 43 - "pytest"
Cohesion: 0.08
Nodes (23): Run, run(), main(), FirstOrder, Proportional, one(), test_a_disturbance_moves_the_output(), test_a_measurement_that_is_not_a_number_gives_the_lowest_output() (+15 more)

### Community 44 - "pathlib"
Cohesion: 0.18
Nodes (4): Task `tpl-data`: a project template for data analysis, DataError, read_csv(), Task `base-report`: one command makes the report again from the raw data

### Community 45 - "test_checksum.cpp"
Cohesion: 0.08
Nodes (12): Task `tpl-firmware`: a project template for microcontroller firmware (Arduino and STM32, with PlatformIO), app_version(), main(), check_result(), main(), loop(), send(), setup() (+4 more)

### Community 48 - "MainWindow"
Cohesion: 0.11
Nodes (6): main(), MainWindow, application(), FakeBoard, test_closing_it_closes_the_board(), test_it_shows_the_last_value()

### Community 51 - "How @NAME@ looks and behaves"
Cohesion: 0.50
Nodes (3): Every screen, Hardware and measures, when there are, How @NAME@ looks and behaves

### Community 95 - "webhmi/files/tests/test_main.py"
Cohesion: 0.14
Nodes (5): Task `tpl-webhmi`: a project template for control panels for hardware in the browser, client(), Clock, test_latest(), test_the_page_is_served()

### Community 96 - "test_care.sh"
Cohesion: 0.10
Nodes (37): cache_env(), cpu_all(), cpu_join(), cpu_leave(), cpu_live(), cpu_lock(), cpu_pin(), cpu_share() (+29 more)

### Community 97 - "numpy"
Cohesion: 0.24
Nodes (5): main(), pulses(), test_the_peaks_are_where_it_says(), test_the_same_seed_gives_the_same_signal(), Task `base-filter`: keep the band that matters, and say what it costs

### Community 110 - "test_tidy.sh"
Cohesion: 0.18
Nodes (12): CFO_INTERACTIVE, CFO_NO_DEPS, CFO_NO_MODEL, CFO_SYSTEM_BIN, CFO_TOOLS, check(), CODEFO_CONFIG_DIR, GIT_CONFIG_NOSYSTEM (+4 more)

### Community 112 - "7. Other setups"
Cohesion: 0.25
Nodes (8): 7.1 Another Linux distribution, 7.2 Another model server (Ollama, vLLM, LM Studio…), 7.3 Another agent CLI, 7.4 No GPU, CPU-only, or a single machine, 7.5 Several servers, several GPUs, 7.6 Keeping a project tidy, 7.7 Another captain, 7. Other setups

### Community 113 - "2. Prepare the server"
Cohesion: 0.29
Nodes (7): 2.0 Let CodeFO do it, 2.1 Toolchain, 2.2 GPU driver and CUDA, 2.3 Choosing a model, 2.4 llama.cpp, 2.5 The agent CLI, 2. Prepare the server

### Community 116 - "simulate"
Cohesion: 0.33
Nodes (4): simulate(), test_a_bad_parameter_is_named(), test_a_case_with_a_known_answer(), test_the_same_seed_gives_the_same_result()

### Community 117 - "CodeFO: its DNA"
Cohesion: 0.50
Nodes (3): CodeFO: its DNA, Decisions that hold, Principles

### Community 118 - "@NAME@: its DNA"
Cohesion: 0.50
Nodes (3): Decisions that hold, @NAME@: its DNA, Principles

### Community 125 - "MostFrequent"
Cohesion: 0.23
Nodes (5): MostFrequent, main(), test_a_tie_is_the_lowest(), test_it_says_the_most_frequent_class(), Task `base-train`: one command, one configuration, one result that can be repeated

### Community 127 - "hmi/files/tests/test_simulated.py"
Cohesion: 0.31
Nodes (6): Clock, make(), test_a_reading_every_100_ms(), test_it_answers_that_it_is_there(), test_orders_that_are_refused_change_nothing(), test_the_value_goes_to_the_target()

### Community 128 - "webhmi/files/tests/test_simulated.py"
Cohesion: 0.31
Nodes (6): Clock, make(), test_a_reading_every_100_ms(), test_it_answers_that_it_is_there(), test_orders_that_are_refused_change_nothing(), test_the_value_goes_to_the_target()

### Community 130 - "example"
Cohesion: 0.39
Nodes (4): example(), test_the_first_two_columns_say_the_class(), test_the_same_seed_gives_the_same_data(), test_the_shapes()

### Community 132 - "typing"
Cohesion: 0.12
Nodes (7): create_app(), body_of(), checksum(), with_sum(), body_of(), checksum(), with_sum()

### Community 133 - "Dataset"
Cohesion: 0.29
Nodes (3): Task `tpl-ai`: a project template for machine learning, Dataset, Task `base-split`: a part to learn and a part to test, that share nobody

### Community 137 - "get.sh"
Cohesion: 0.67
Nodes (5): bad(), fetch(), put(), get.sh script, sum()

### Community 138 - "The boards"
Cohesion: 0.33
Nodes (5): Another F4, Arduino Mega, Every AVR (Mega, Uno, Nano, Leonardo, Micro), STM32F4, The boards

### Community 139 - "sweep.sh"
Cohesion: 0.42
Nodes (9): alive(), clean_run(), drop(), in_use(), inside(), prune(), running(), sweep.sh script (+1 more)

### Community 140 - "The design"
Cohesion: 0.40
Nodes (4): If it is a serious game, The design, The game, The look

### Community 141 - "public/main.js"
Cohesion: 0.50
Nodes (4): refresh(), show(), state, value

### Community 143 - "The farm: using the server's CPUs"
Cohesion: 0.25
Nodes (8): Good uses, Not for the farm, The build cache, The cores, The disk, The farm: using the server's CPUs, The summary, What already passed

### Community 144 - "1. What you need before you start"
Cohesion: 0.50
Nodes (4): 1. What you need before you start, Accounts and access, Hardware, Software

## Knowledge Gaps
- **109 isolated node(s):** `PATH`, `PATH`, `Avalonia (12.2.2)`, `Avalonia.Desktop (12.2.2)`, `Avalonia.Themes.Fluent (12.2.2)` (+104 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 748 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **173 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Session` connect `Session` to `Input`?**
  _High betweenness centrality (0.017) - this node is a cross-community bridge._
- **What connects `PATH`, `PATH`, `Avalonia (12.2.2)` to the rest of the system?**
  _109 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `cfo` be split into smaller, more focused modules?**
  _Cohesion score 0.10628019323671498 - nodes in this community are weakly interconnected._
- **Why does `Task `tpl-game`: a project template for video games, serious games included` connect `Input` to `Session`?**
  _High betweenness centrality (0.015) - this node is a cross-community bridge._
- **Should `package.json` be split into smaller, more focused modules?**
  _Cohesion score 0.07179487179487179 - nodes in this community are weakly interconnected._
- **Should `README.md` be split into smaller, more focused modules?**
  _Cohesion score 0.10144927536231885 - nodes in this community are weakly interconnected._
- **Should `test_gates.sh` be split into smaller, more focused modules?**
  _Cohesion score 0.12631578947368421 - nodes in this community are weakly interconnected._