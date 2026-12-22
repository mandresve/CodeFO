# Task `tpl-game`: a project template for video games, serious games included

Size: medium
Kind: code
Depends on: tpl-cpp

**Context budget:** read `docs/TEMPLATES.md`, then every file under `templates/projects/cpp/`, once each: that is the pattern to copy, with the same style
and level of detail, tasks included. Do not read `bin/cfo` nor `tests/`.

**Data that is the same in every template.** Files say `@NAME@` (the project) and `@SLUG@` (the same in small letters with `-`). `@ABOUT@` only in
`README.md`. It has to run on macOS and on any Linux, with only what `NEEDS` lists, also on a machine without a screen or a serial port.

`docs/DESIGN.md` and the rules for screens come from the shared part `ui` (`templates/parts/ui/`): do not repeat them.

**Rule.** `cfo init --template game` gives a 2D game in C++17 with raylib: the rules are a pure library that is tested without a window, and the window only draws and reads keys.

`README.md` starts with `# @NAME@` and `@ABOUT@`, as in the pattern: CodeFO puts its header, badges and footer. `BADGES='...'` in `template.conf` names the main libraries that
`NEEDS` does not have, such as `FastAPI, SQLite 3`; no badge for Python, C++ or CMake versions already in `NEEDS`.

**Files**, all in `templates/projects/game/`:
- `template.conf`: `TITLE='Video game or serious game: C++17 and raylib, rules tested without a window'`, `TEST='sh check.sh'`, `NEEDS='cmake 3.16, c++ 8.0'`, `IGNORE='build/ build-game/'`, `INCLUDE='ui'`, `TOOLS='frontend-design'`. No `QUESTIONS`.
- `files/check.sh`: the one of `cpp`. `files/play.sh`: configures `build-game` with `-DGAME_WINDOW=ON -DCMAKE_BUILD_TYPE=Release`, builds it and runs `build-game/@SLUG@`.
- `files/CMakeLists.txt`: the one of `cpp`, but the program is only built with the option `GAME_WINDOW` (OFF), which gets raylib 5.5 with `FetchContent` (`https://github.com/raysan5/raylib.git`, tag `5.5`, `GIT_SHALLOW`, examples off) and does not apply `-Werror` to it. So the tests need no network.
- `files/src/core/world.h/.cpp`: `struct Input { bool left, right, up, down; }`, `struct World { std::uint64_t tick; int x, y; }` (thousandths of a unit), `step(World&, const Input&)`: 60 steps each second, 100 for each step, opposite keys cancel, kept inside 0..100000.
- `files/src/main.cpp`: a resizable raylib window with a square that moves with the arrows or WASD, and `step` for each 1/60 of a second that has passed (at most 5 in a frame).
- `files/tests/check.h` of `cpp`, `files/tests/test_world.cpp`: each direction, the edges, opposite keys, the same inputs give the same world.
- `files/README.md`: `sh check.sh`, `sh play.sh`; on Linux raylib needs the X11 or Wayland headers. `files/docs/DESIGN.md`: to fill in: the player, what they do each minute, how they win and lose, the look; and for a serious game: what they must learn or practise, how the game
  shows it, how it will be measured, with whom it will be tried.
- `agents.md`: as in `cpp`: `src/core/` never includes raylib, whole numbers instead of `float`, random numbers from a seed in the world; `src/main.cpp` has no rules; numbers of the design in one file; nobody in the crew judges how it looks or feels: the captain asks the user. It has a `Tests: ` item.

**First tasks** in `tasks/`, with every section of the `cpp` ones, all signatures, values and test names written out:
- `base-random`: the one of `cpp`, byte for byte.
- `base-replay` (small, code): `src/core/replay.h/.cpp`: records one `Input` for each step as text (a letter from `a` to `p` for the four keys, repeats as `a120`), reads it back (a bad text is an error with its position) and plays it: the same world.
- `base-session` (medium, code): `src/core/session.h/.cpp`: for serious games (delete this task if the game only entertains): `Session` with a random code, never a name; `start_goal(id, tick)`, `attempt(id, tick, right)`, `finish_goal(id, tick)`; `to_csv()` with `session,goal,event,tick,right`; a summary for each goal: attempts, right ones, ticks until it was
  reached; events out of order are refused.
- `base-goal` (medium, code, `Depends on: base-random base-replay`): a thing to collect in `src/core/world.*` that appears at a random place inside, never within 5000 of the player, gives 1 point at under 3000 (squared distance, no `float`), and appears again; 60 seconds end the game; drawn in `src/main.cpp` with points and time.

**Tests.** The gate runs `tests/test_templates.sh`, which makes a project from every template and runs its tests. While you work:
`CFO_TEST_NETWORK=1 sh tests/test_templates.sh game`. It must end with 0 failed and must not say "not run: the tests of game".

**Out of scope.** Every file outside `templates/projects/game/`. More dependencies, linters, Docker, CI files.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
