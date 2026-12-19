# Task `<task-id>`: <one line: what the player/user gets>

<!-- Copy to .codefo/tasks/<task-id>.md, fill in, commit, then `cfo run <task-id>`.
     One feature or fix per task. -->

<!-- Needs other tasks merged first? Add a line "Depends on: <id> <id>". Without it the task is independent. -->

<!-- Size picks the lane: small (≤ ~80 lines, 1–3 files, one pattern to copy), medium (≤ ~300 with tests, ≤ ~10 files),
     large (several parts that must fit together). Larger than that, or not specified yet: split it. docs/TASKS.md -->
Size: medium

<!-- Kind: code, tests, fix, refactor, data, ui or docs. CodeFO gives the task to the lane with the best reviews at it
     (`cfo crew <task-id>` shows the ranking). To choose yourself add a line "Prefer: <lane> <lane>". -->
Kind: code

**Context budget:** read each file once, only the line ranges named here (`sed -n`); keep notes in your todo list.
Patterns to copy: <a commit or file that already does something similar: `git show <hash> --stat`>.

**Rule.** <the behaviour, in plain words; every number and edge case>

**Data.** <files and the exact keys/values to add>

**Code.** <file:line ranges, function signatures, where each change goes>

**Strings / UI.** <exact keys and texts, every language the project has>

**Tests.** <file, test names and what each asserts, including failure cases>

**Out of scope.** <what not to touch; decisions to leave as open questions in the report>

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
