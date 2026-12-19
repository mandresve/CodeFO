# Writing tasks the local model can finish

A task file (`.codefo/tasks/<id>.md`, from `templates/task.md`) is the agent's whole world. It reads the project's
`AGENTS.md`, then the task, then only what the task names. The quality of the result follows the quality of the
spec more than anything else.

## Size

Each spec says its size on a line of its own, `Size: small`, `medium` or `large`. CodeFO places it on the lightest lane
whose `--takes` allows it (the table is in [CLAUDE.md](../CLAUDE.md#use-every-resource)). Without the line any lane may
take it, in the order of `LANES`.

- One feature or fix, about 150 changed lines plus tests, at most about 10 files of context.
- If it needs more, split it, for example: the data and simulation first, then the UI, then the polish.
- A task should take the model 10–40 minutes. If it takes longer, the spec left it exploring.

## Kind, and who does it

`Kind:` says what the task is about: `code`, `tests`, `fix`, `refactor`, `data`, `ui` or `docs`. Among the lanes that take the
size, CodeFO puts first the ones with the best reviews at that kind. `cfo crew <id>` shows the order and the reasons. If you
know better, add `Prefer: <lane> <lane>` to the spec: those go first, in that order, when the project accepts them and they
take the size. How the ranking works is in [SERVERS.md](SERVERS.md#who-is-best-for-a-task).

## What a good spec contains

1. **The rule in plain words**, with every number and edge case. ("Level 0 = locked; becomes 1 at the first
   star; each tome +1 up to 5; costs 1, 2, 3, 4.")
2. **Exact places:** `file:line` ranges and the function or struct to change. Give the anchors with `grep -n`
   yourself before writing the spec, so the agent never has to search.
3. **Patterns to copy:** "copy how `X` does it (`git show <hash> --stat`)". This is the best way to get
   idiomatic code.
4. **Interfaces:** the signatures, field names, enum values and error codes, written out.
5. **Data and strings:** the keys and values, in every language the project has.
6. **Tests:** the file, test names and the assertions, including the failure cases and "nothing changes on
   failure".
7. **Out of scope:** what not to touch. Tell it to leave decisions it cannot make as open questions in its report.
8. **Context budget:** "read each file once, only the ranges named; keep notes in your todo list".

## Anti-patterns (each one seen)

- "Add feature X like the others": the model explores and runs out of context.
- Specs without line ranges: the model reads whole files repeatedly.
- Unstated values ("a reasonable cost"): the model invents numbers that you must then review and replace.
- Tasks mixing a design choice with code: the model picks something, often not what you wanted.
- Long reasoning-heavy tasks without "never write code in your reasoning": the output limit runs out before any
  file is written. (The agent prompt now says it; keep the output limit ≥ 32k.)

## Example

The first project's `hero-tomes` task: about 70 lines of spec, about 130 lines of code plus 150 of tests. The model finished it
on the first run in about 35 minutes. The review fixed one line of indentation and one merge conflict in a log.
