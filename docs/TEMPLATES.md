# Project templates

In an empty folder, `cfo init` asks what you want to build and gives you a project that already runs: git, a small starter with real
tests, `docs/DNA.md` (what it is, for good) and `docs/BRIEF.md` (what to do now) with what you answered, `AGENTS.md` for the crew, `CLAUDE.md` for the captain, and the first tasks, already
specified. The captain adapts those to the brief instead of writing them from nothing, which is where the tokens are saved.

```sh
mkdir my-shop && cd my-shop
cfo init                                   # asks: what to build, a few questions, the remote repository
cfo init --yes --template api --about 'Orders of a bakery' --set ITEM=order --set 'FEATURES=take an order; mark it as paid'
```

| To build | Templates |
|---|---|
| Programs | `cli` (Python), `rust`, `cpp`, `c` |
| Screens | `web` (React), `site` (plain HTML), `csharp` (desktop, Avalonia), `game` (C++ and raylib, serious games too) |
| Services | `api` (FastAPI) |
| Hardware | `firmware` (PlatformIO and the Arduino IDE: Arduino Mega, Uno, Nano, Leonardo, Micro and Uno R4; STM32F4 Nucleo, Black Pill and Discovery; Blue Pill; `--set BOARD=nucleo_f446re` chooses), `hmi` (desktop panel by serial), `webhmi` (the same in the browser), `control` (PID, fuzzy, adaptive) |
| Science and AI | `ai` (scikit-learn), `data` (pandas), `research`, `signals` (biomedical, biomechanical), `openbci` |
| Anything else | `other`: the documents and the way of working, without starter code |

`firmware`, `hmi` and `webhmi` speak the same protocol, `docs/PROTOCOL.md`.

`cfo templates` lists them, `cfo templates show NAME` says what one asks and contains. `other` is for everything else: the documents
without code, and the captain chooses the language with you.

**It runs anywhere.** No template expects a server. `NEEDS` is checked on this machine and on each of your servers, and a missing or
old program is a warning, not an error. With only this machine, `cfo start --local` gives you a crew without a GPU, and without any crew
`cfo plan` guides the captain through the same tasks in order (`cfo done TASK` after each).

**A folder with code never gets a starter.** What a new GitHub repository brings (README, LICENSE, .gitignore) is fine, and stays.

## The languages

`cfo init` asks for the language of the README and the documents (`--lang Spanish`); your captain proposes the one you write to it in. Code, comments and
commits are in English, which every tool and model knows best; `--code-lang` changes it. Templates are written in English, so for another language there is one more
first task, `base-language`: the crew translates the documents, not the captain.

The README has a header with the project's badges, made from `NEEDS` and `BADGES`, and a footer. One that you wrote yourself is never touched.

## The remote repository

`cfo git` says who signs your commits and whether you can push to `origin`. It asks the remote with a trial push that sends nothing, and says
how to fix what fails: the key, the login, the address, the permission. `--remote URL` sets `origin` when there is none; `--github` creates a **private**
repository with GitHub's `gh`, and only `--public` a public one. CodeFO never pushes there: you run `git push -u origin main`.

## Screens, and skills made by others

Templates with screens bring `docs/DESIGN.md`, decided once by you and the captain, an `interface` skill that says how to go from there at a low cost, and Anthropic's
`frontend-design` plugin (`TOOLS` in `.codefo/config`).

A skill is only worth its tokens when it knows what the model does not. So a template names few (`SKILLS`), read by us and fixed to a commit: `signals` and
`openbci` bring `neurokit2`, by K-Dense (MIT). It asks the agent to cite its authors' paper in your documents: the project's rules leave that decision to you.
Add others with `cfo skill add OWNER/REPO FOLDER`, after reading them: they are instructions that your agent will follow. Some with a clear licence, not included:

| Skill | For |
|---|---|
| `nextlevelbuilder/ui-ux-pro-max-skill` (MIT), `dickwu/apple-design-skill` (MIT) | more on design, for a product where the look is the point |
| `gamedev-skills/awesome-gamedev-agent-skills` `skills/disciplines/game-feel` (Apache) | how a game answers to the player |
| `alexex1993/mcu-skills` `skills/avr/...`, `skills/stm32/...` (MIT) | the pins and limits of one board |
| `K-Dense-AI/scientific-agent-skills` `skills/statistical-analysis` (MIT) | choosing and reporting statistical tests |

## Your own templates

```sh
cfo templates copy api my-api              # to ~/.config/codefo/templates/my-api
```

Yours win over CodeFO's: copy `cli` to `cli` and every new `cli` project is made your way. A template is a folder:

| Part | What it is |
|---|---|
| `template.conf` | settings, read as shell: only use templates you trust |
| `files/` | copied into the project as they are, folders and modes included |
| `agents.md` | the "This project" part of `AGENTS.md`: commands, layout, conventions. The crew reads it on every task, so keep it short |
| `tasks/<id>.md` | the first tasks, written like any other ([TASKS.md](TASKS.md)), up to ~200 lines each |

A `CLAUDE.md`, `AGENTS.md`, `docs/DNA.md` or `docs/BRIEF.md` inside `files/` replaces CodeFO's. A `README.md` that starts with `# @NAME@` gets the header and the footer; any other stays as it is.

| `template.conf` | |
|---|---|
| `TITLE` | the line in the list |
| `TEST` | the command that runs the tests, on any machine |
| `SETUP` | shell to run before it, when it needs any |
| `NEEDS` | programs and their oldest version, `python3 3.9, node 20`. Each must answer `--version`. `cfo init` installs what is missing and copies the list to `.codefo/config` |
| `IGNORE` | lines for `.gitignore`, separated by spaces |
| `QUESTIONS` | `KEY|default|question`, a line each. The answer is one word that code can use |
| `BADGES` | more badges for the README, `React 19, SQLite 3`; those of `NEEDS` come by themselves |
| `TOOLS` | tools besides Ponytail and Graphify: `frontend-design` |
| `SKILLS` | skills made by others: `OWNER/REPO@COMMIT:FOLDER`, with the whole commit |
| `INCLUDE` | shared parts of CodeFO (`templates/parts/`), copied too: `pycheck` (tests in their own Python environment), `notebooks` (Jupyter, with its skill for Claude Code), `ui` (the design brief and its skill), `serial` (the protocol between a board and its panel) |
| `NETWORK=1` | its tests download dependencies (only CodeFO's own suite reads this) |

Every file of the template can use these keys:

| Key | What it becomes |
|---|---|
| `@NAME@` · `@SLUG@` | the project's name · in small letters with `-`, for commands and packages |
| `@DATE@` · `@TEMPLATE@` | today · the template's name |
| `@ITEM@`, or any key in `QUESTIONS` | that answer |
| `@ABOUT@` `@USERS@` `@FEATURES@` `@LIMITS@` | the brief. Free text, so they are only replaced in `.md` files |

To propose one for CodeFO, put it in `templates/projects/` and run `CFO_TEST_NETWORK=1 sh tests/test_templates.sh NAME`.
