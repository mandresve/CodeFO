# Task `<task-id>`: <one line: what the player/user gets>

<!-- Copy to .codefo/tasks/<task-id>.md, fill in, commit, then `cfo run <task-id>`.
     Size: one feature or fix, ≤ ~150 changed lines plus tests, ≤ ~10 files of context. -->

<!-- Needs other tasks merged first? Add a line "Depends on: <id> <id>". Without it the task is independent. -->

**Context budget:** read each file once, only the line ranges named here (`sed -n`); keep notes in your todo list.
Patterns to copy: <a commit or file that already does something similar: `git show <hash> --stat`>.

**Rule.** <the behaviour, in plain words; every number and edge case>

**Data.** <files and the exact keys/values to add>

**Code.** <file:line ranges, function signatures, where each change goes>

**Strings / UI.** <exact keys and texts, every language the project has>

**Tests.** <file, test names and what each asserts, including failure cases>

**Out of scope.** <what not to touch; decisions to leave as open questions in the report>

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
