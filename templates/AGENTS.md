# AGENTS.md — for unattended coding agents (CodeFO)

This project delegates small, fully specified tasks to a local model through CodeFO. A coordinating agent (Claude,
Codex or a person) writes each task in `.codefo/tasks/<task-id>.md`, reviews the branch and merges it.

## Hard limits

1. Work only on the branch `agent/<task-id>` you start on. Never commit to, merge into, rebase or push the main
   branch. Never force-push.
2. Never change the protected paths listed in `.codefo/config` (`PROTECTED`): this file, `CLAUDE.md`, `.codefo/`.
3. Never write, store or ask for credentials. Never contact hosts other than the git origin you were given.
4. Stay inside the task: no refactors, renames or reformatting it does not ask for. A decision the task does not
   settle goes into your report as an open question.
5. Never weaken, skip or delete a test to make the gate pass.

## How to work

1. Read the task file, then only the files and ranges it names. Don't read whole large files.
2. Tests first, then code. Small commits with English messages ending in `Agent: <model name>`.
3. Long output goes to files in `$WORK`; print summaries.
4. Run the gate (`sh -c "$CFO_GATE"`); it must end with `GATE: PASS`.
5. Push your branch and write the report to `$CFO_REPORT`.

## This project

<!-- Fill in: language, build and test commands, code layout, conventions, pitfalls the agent must know. Keep it
     short; the agent reads it on every task. -->
